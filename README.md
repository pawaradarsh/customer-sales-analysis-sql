# Customer & Sales Analysis Using SQL

## Project Overview

SQL analysis of the Olist Brazilian E-Commerce dataset (2016 to 2018), covering customers, orders, payments and product categories. It answers 15 business questions using MySQL.

## Business Problem

An e-commerce business needs to understand who its customers are, what sells, how customers pay, how orders are fulfilled and how sales change over time.

## Dataset

| Item | Detail |
|---|---|
| Source | Brazilian E-Commerce Public Dataset by Olist (Kaggle) |
| Customers | 96,096 unique |
| Orders | 99,441 |
| Order items | 112,650 |
| Payment records | 103,886 |

Tables used: `olist_customers`, `olist_orders`, `olist_order_items`, `olist_order_payments`, `olist_products`. Data files are not included in this repository.

## Tools and Concepts

MySQL, MySQL Workbench, joins, aggregations, `CASE`, `HAVING`, subqueries, CTEs, `ROW_NUMBER` and `RANK`.

## Workflow and Data Preparation

1. Imported the CSV files into MySQL.
2. Checked row counts and reloaded three tables that had imported only partially.
3. Used `customer_unique_id` to identify each person, because `customer_id` is created per order.
4. Wrote queries for the 15 business questions.

## Key Results

| Metric | Value |
|---|---:|
| Total item sales (excluding freight) | R$ 13,591,643.70 |
| Total freight | R$ 2,251,909.54 |
| Delivered orders | 96,478 (97.02%) |
| Repeat customers | 2,997 (about 3.1%) |
| Customers with no delivered order | 2,738 |
| Customers spending above average | 27,889 |

## Key Business Insights

- **Few customers return:** only about 3.1% placed more than one order.
- **Credit card dominates:** R$ 12.54M, about 78% of payment value. Boleto is second at R$ 2.87M.
- **Top categories:** `beleza_saude` (health and beauty, R$ 1.26M), `relogios_presentes` (watches and gifts, R$ 1.21M) and `cama_mesa_banho` (bed, bath and table, R$ 1.04M).
- **Sales grew through 2017** and peaked in November 2017 at R$ 1.01M. From January to August 2018 they stayed between R$ 0.84M and R$ 1.00M.
- **Category leaders changed:** `cama_mesa_banho` led 2017 and `beleza_saude` led 2018.

## Business Recommendations

1. Test ways to bring first-time buyers back, such as follow-up offers.
2. Keep stock and promotions strong in the top categories.
3. Keep credit card and boleto payments reliable.
4. Find out why 625 orders were canceled and 609 were unavailable.
5. Plan inventory early for November, and confirm the pattern with more years of data.

## Project Folder Structure

```text
├── sql
│   └── customer_sales_analysis.sql
└── README.md
```

## Limitations

- The data for 2016, September 2018 and later months is incomplete.
- Sales and payment totals include all order statuses, including canceled orders.
- One order can use more than one payment type.
- The analysis describes patterns and does not explain their causes.

## Conclusion

The business has a high delivery rate but very few repeat customers. Improving repeat purchases is a clear area to explore.
