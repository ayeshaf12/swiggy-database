# 🍔 Swiggy Sales Analysis | SQL Data Modeling & Business Intelligence

An end-to-end SQL data engineering and analytics project analyzing **197,401 food delivery orders** across India [0.1.1]. This project transforms raw transactional data into a performance-optimized **Star Schema** to uncover revenue drivers, regional demand, customer spending behavior, and cuisine performance [0.1.1].

---

## 📊 Key Business Metrics (KPIs)
* **Total Orders:** 197,401 [0.1.1]
* **Total Revenue:** ₹53.00 Million INR [0.1.1]
* **Average Dish Price:** ₹268.50 INR [0.1.1]
* **Average Rating:** 4.34 / 5.0 [0.1.1]

---

## 🛠️ Project Workflow

### 1. Data Cleaning & Validation
Before modeling, the raw dataset (`swiggy_data`) underwent strict data quality checks [0.1.1]:
* **Null & Empty String Checks:** Verified completeness across critical fields (`State`, `City`, `Order_Date`, `Restaurant_Name`, `Location`, `Category`, `Dish_Name`, `Price_INR`, `Rating`, `Rating_Count`) [0.1.1].
* **Duplicate Detection & Removal:** Grouped records across business-critical columns and used `ROW_NUMBER()` window functions to deduplicate records while preserving unique orders [0.1.1].

### 2. Dimensional Modeling (Star Schema)
To eliminate redundancy and optimize analytical queries, the cleaned data was structured into a **Star Schema** [0.1.1]:
* **Fact Table:**
  * `fact_swiggy_orders` — Stores measurable metrics (`Price_INR`, `Rating`, `Rating_Count`) and foreign keys linking to all dimension tables [0.1.1].
* **Dimension Tables:**
  * `dim_date` — Full date, Year, Month, Month Name, Quarter, Day, and Week [0.1.1].
  * `dim_location` — State, City, and granular Location [0.1.1].
  * `dim_restaurant` — Distinct restaurant names [0.1.1].
  * `dim_category` — Food categories and cuisines [0.1.1].
  * `dim_dish` — Distinct dish names [0.1.1].

---

## 🔍 Key Analytical Insights

* **📅 Temporal Trends:** Q2 2025 recorded the highest order volume (74,154 orders), with January (25,393) and August (25,227) leading monthly demand [0.1.1]. Weekend orders peak on **Saturdays** (28,933) and **Sundays** (28,469) [0.1.1].
* **📍 Geographic Performance:** **Bengaluru** (Karnataka) dominates both order volume (20,072 orders) and revenue (₹5.46M), followed by **Lucknow** (₹3.12M) and **Hyderabad** (₹3.02M) in revenue [0.1.1].
* **🍽️ Top Restaurants & Dishes:** National QSR chains lead revenue—**KFC** (₹4.25M), **McDonald's** (₹3.34M), and **Pizza Hut** (₹2.13M) [0.1.1]. *Veg Fried Rice*, *Choco Lava Cake*, and *Jeera Rice* rank as the most frequently ordered dishes [0.1.1].
* **💰 Customer Spending Buckets:** Over **56%** of all orders fall within the **₹100–₹299** mid-range price bracket (56,189 orders in ₹100–199; 54,567 orders in ₹200–299) [0.1.1].
* **⭐ Customer Satisfaction:** Ratings are heavily concentrated between **4.3 and 4.6**, with **4.40** being the most frequent rating (85,642 orders) [0.1.1].

---

## 💻 Tech Stack
* **Database / SQL Dialect:** Microsoft SQL Server (T-SQL)
* **Concepts Used:** Window Functions (`ROW_NUMBER`), CTEs, Star Schema Design, Aggregations, Joins, Conditional Logic (`CASE`) [0.1.1]

---

## 📂 Repository Structure
```text
├── 01_data_cleaning.sql        # Null checks, blank validation, and deduplication
├── 02_star_schema_ddl.sql      # Fact and dimension table creation & population
├── 03_kpi_and_analysis.sql     # Core KPIs, temporal, location, food, and spend queries
├── images/                     # ERD diagram and query output screenshots
└── README.md                   # Project documentation
