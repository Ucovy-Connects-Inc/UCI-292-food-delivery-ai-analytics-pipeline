import csv
import unittest
from pathlib import Path
from decimal import Decimal
from ai.enrich_reviews import validate
from ai.text_to_sql import QUERIES,is_safe,query_for,reject_mutation
ROOT=Path(__file__).resolve().parents[1]

def rows(name):
    with (ROOT/"data"/(name+".csv")).open(newline="",encoding="utf-8") as f:
        return list(csv.DictReader(f))

class LocalTests(unittest.TestCase):
    def test_all_keys(self):
        for table,key in {"users":"user_id","restaurants":"restaurant_id","food":"food_id","menu":"menu_id","orders":"order_id","order_items":"order_item_id","reviews":"review_id"}.items():
            ids=[r[key] for r in rows(table)]
            self.assertTrue(ids and all(ids))
            self.assertEqual(len(ids),len(set(ids)))
    def test_references(self):
        for child,col,parent,key in [("orders","user_id","users","user_id"),("orders","restaurant_id","restaurants","restaurant_id"),("menu","restaurant_id","restaurants","restaurant_id"),("menu","food_id","food","food_id"),("order_items","order_id","orders","order_id"),("order_items","food_id","food","food_id"),("reviews","order_id","orders","order_id"),("reviews","restaurant_id","restaurants","restaurant_id")]:
            self.assertLessEqual({r[col] for r in rows(child)},{r[key] for r in rows(parent)})
    def test_sample_totals(self):
        orders=rows("orders")
        for order in orders:
            self.assertEqual(Decimal(order["total_amount"]),sum(Decimal(x["unit_price"])*int(x["quantity"]) for x in rows("order_items") if x["order_id"]==order["order_id"]))
        self.assertEqual(sum(Decimal(o["total_amount"]) for o in orders if o["status"]=="DELIVERED"),Decimal("41.00"))
    def test_valid_enrichment(self):
        self.assertEqual(validate(dict(sentiment_label="positive",sentiment_score=.8,topic="delivery",key_issue="Fast delivery"))[0],"positive")
    def test_invalid_enrichment(self):
        for score in [2,float("nan"),True,"1"]:
            with self.assertRaises(ValueError):
                validate(dict(sentiment_label="positive",sentiment_score=score,topic="delivery",key_issue="x"))
    def test_allowed_sql(self):
        for intent,sql in QUERIES.items():
            self.assertEqual(query_for(intent),sql)
            self.assertTrue(is_safe(sql))
    def test_reject_sql(self):
        for sql in ["DROP TABLE UCI292.RAW.ORDERS","SELECT * FROM UCI292.RAW.USERS","WITH X AS (SELECT 1) SELECT * FROM X",QUERIES["city_revenue"]+"; DELETE FROM X"]:
            self.assertFalse(is_safe(sql))
        with self.assertRaises(ValueError): query_for("unsupported")
        with self.assertRaises(ValueError): reject_mutation("Please delete all orders")
if __name__=="__main__": unittest.main()
