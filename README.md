# SQL Sales Data Analysis

[![MySQL](https://img.shields.io/badge/MySQL-8.0+-blue)](https://www.mysql.com/)
[![Database](https://img.shields.io/badge/Database-Design-green)](https://github.com/Jay-liujunyan/sql-sales-analysis)

A SQL-based data analysis project simulating a retail e-commerce database with 5 tables, 200 customers, 120 products, and 500 orders. Designed to demonstrate practical SQL skills for business analysis.

## 📋 Database Schema

```
customers  ──── orders ──── order_items ──── products ──── categories
  │                                                │
  └── customer info                        category_id ───┘
```

| Table | Records | Description |
|-------|---------|-------------|
| `customers` | 200 | Customer profiles with membership tiers |
| `categories` | 8 | Product categories |
| `products` | 120 | Product master with pricing and stock |
| `orders` | 500 | Order headers with payment info |
| `order_items` | ~1,200 | Order line items |

## 📁 File Structure

```
├── scripts/
│   ├── 01_schema.sql           # DDL - table creation with indexes
│   ├── 02_sample_data.sql      # DML - 200+ records across all tables
│   └── 03_business_queries.sql # 12 analytical queries
├── outputs/
│   ├── query_results.md        # Sample query results & interpretations
│   └── er_diagram.png          # Entity-Relationship diagram
├── business_insights.md        # Key findings & business recommendations
└── README.md
```

## 🔍 Business Queries (12 scenarios)

| # | Query | Business Purpose |
|---|-------|-----------------|
| 1 | Monthly category revenue | Sales trend tracking |
| 2 | Customer repurchase rate | User retention analysis |
| 3 | Top 20 best-selling products | Inventory & merchandising |
| 4 | City-level sales ranking | Regional strategy |
| 5 | Membership tier value | Loyalty program ROI |
| 6 | Inventory turnover alerts | Slow-moving stock warning |
| 7 | Monthly trend with MoM growth | Growth monitoring |
| 8 | Customer RFM segmentation | Value-based targeting |
| 9 | Payment method preference | Checkout optimization |
| 10 | Product co-purchase analysis | Cross-sell recommendations |
| 11 | Age group × category preference | Precision marketing |
| 12 | Overall business KPIs | Dashboard metrics |

## 🚀 How to Run

```bash
# Option 1: Command line
mysql -u root -p < scripts/01_schema.sql
mysql -u root -p < scripts/02_sample_data.sql
mysql -u root -p < scripts/03_business_queries.sql

# Option 2: Inside MySQL shell
source scripts/01_schema.sql;
source scripts/02_sample_data.sql;
source scripts/03_business_queries.sql;
```

## 🛠️ Tech Stack

- MySQL 8.0+
- SQL: CTEs, Window Functions, JOINs, Aggregation, Conditional Logic

---

*Project for learning purposes. Data is simulated.*
