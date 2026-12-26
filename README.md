# Customer Shopping Behavior Analysis

An end-to-end analytics project on 3,900 retail purchases: data cleaning and feature engineering in **Python**, business analysis in **SQL (MySQL)**, tested **dbt** models on **BigQuery**, and interactive **Power BI** and **Tableau** dashboards. The aim is to show which factors (discounts, subscriptions, shipping, reviews, demographics) drive spending and repeat purchases, and to turn that into marketing recommendations.

![Customer Behavior Dashboard in Power BI](images/powerbi_dashboard.png)

## Business question

> How can the company use its consumer shopping data to identify trends, improve customer engagement, and optimize marketing and product strategies?

The full brief is in `Business Problem  Document.pdf`.

## Dataset

- 3,900 transactions, 18 columns
- Customer: age, gender, location, subscription status
- Purchase: item, category, amount, season, size, color
- Behavior: discount applied, promo code used, previous purchases, purchase frequency, review rating, shipping type, payment method

## Workflow

**1. Python: cleaning and feature engineering** (`Customer_Shopping_Behavior_Analysis.ipynb`)
- Filled 37 missing review ratings with the median rating of each product category
- Renamed columns to snake_case
- Added an `age_group` column by binning ages, and a `purchase_frequency_days` column
- Found `promo_code_used` duplicated `discount_applied` and dropped it
- Loaded the cleaned data into MySQL with SQLAlchemy

**2. SQL: 10 business questions** (`customer_behavior_sql_queries.sql`)

The queries are written for MySQL, which the notebook loads into. The screenshots in the report PDF come from an earlier run of the same analysis in PostgreSQL, so the results match.

| # | Question |
|---|---|
| 1 | Revenue from male vs. female customers |
| 2 | Customers who used a discount but still spent above average |
| 3 | Top 5 products by average review rating |
| 4 | Average spend with Standard vs. Express shipping |
| 5 | Do subscribers spend more than non-subscribers? |
| 6 | Products most dependent on discounts |
| 7 | Segmenting customers into New, Returning, and Loyal |
| 8 | Top 3 products in each category |
| 9 | Are repeat buyers more likely to subscribe? |
| 10 | Revenue by age group |

Queries use CTEs, `CASE` segmentation, and window functions (`ROW_NUMBER() OVER (PARTITION BY ...)`).

**3. Power BI: dashboard** of revenue, customer segments, and product and shipping trends for stakeholders, with slicers for subscription status, gender, category and shipping type (shown above). Open `dashboard/Customer_Behavior_Dashboard.pbix` in Power BI Desktop; the data is included, so it works without any setup. Like the notebook, the model fills the 37 missing review ratings with their category's median and groups ages into quartiles: Young Adult (18–31), Adult (32–44), Middle-aged (45–57) and Senior (58–70).

**4. Report**: findings and recommendations in `Customer Shopping Behavior Analysis.pdf`.


**5. BigQuery and dbt** (`dbt_bigquery/`)

The same analysis on Google BigQuery, so the numbers come from tested tables instead of one-off queries.

- `stg_purchases` cleans the raw CSV the same way as the notebook, including the 37 missing ratings.
- `fct_purchases` adds the customer segment. Three marts summarize sales by category, product and customer segment.
- 22 tests check keys, allowed values and totals. One compares 12 results with the numbers from the MySQL and Power BI versions, and all 12 match.

Last run on December 25, 2026: 5 models and 22 tests, all passed in 17 seconds. It fits in BigQuery's free sandbox, where tables expire after 60 days, so rerun it to bring them back.

| Category | Purchases | Revenue | Average purchase | Used a discount |
|---|---:|---:|---:|---:|
| Clothing | 1,737 | $104,264 | $60.03 | 42.1% |
| Accessories | 1,240 | $74,200 | $59.84 | 43.8% |
| Footwear | 599 | $36,093 | $60.26 | 43.2% |
| Outerwear | 324 | $18,524 | $57.17 | 44.4% |

To run it:

```bash
export GCP_PROJECT=<your-project-id>
pip install "dbt-core>=1.11,<1.12" "dbt-bigquery>=1.11,<1.13"
gcloud auth application-default login
cd dbt_bigquery
./load_raw.sh
dbt build --profiles-dir .
```

**6. Tableau: interactive dashboard** ([open it on Tableau Public](https://public.tableau.com/app/profile/rohit.chintakindi/viz/CustomerShoppingDashboard_17982636644140/CustomerShoppingDashboard))

[![Customer Shopping Dashboard in Tableau](images/tableau_dashboard.png)](https://public.tableau.com/app/profile/rohit.chintakindi/viz/CustomerShoppingDashboard_17982636644140/CustomerShoppingDashboard)

Revenue by category and age group, the share of purchases discounted for each product, and customers by segment. Click a category or an age group to filter the rest of the dashboard. The totals match the MySQL, Power BI and BigQuery results.

**7. Excel what-if model and recommendation deck** (`what-if-analysis/`)
- `Discount_Policy_What_If_Model.xlsx`: an Excel model, built with live formulas on the 3,900 purchases, that compares three discount policies (current, subscriber-only, no discounts) on revenue and gross profit. Gross margin, discount depth and customer retention are editable inputs; a sensitivity table shows the profit change across discount depths and retention rates, and a break-even cell gives the retention needed for removing a discount to pay off.
- `Discount_Policy_Recommendation.pptx`: a 5-slide deck presenting the findings and a recommendation to leadership.
- Result at the default assumptions (40% margin, 10% discount depth, 80% / 70% retention): subscriber-only discounts raise gross profit by about $817 (+0.9%), while removing all discounts lowers it by about $575. Removing a discount pays off only if at least 75% of those orders still happen at full price.
- The dataset has no costs or discount sizes, so these inputs are assumptions; the model shows direction and break-even points, not forecasts.

## Key findings

- **$233K total revenue** across 3,900 purchases; male customers account for about two-thirds of it ($158K vs. $75K), while average order value is about the same (~$60).
- **Subscribers don't spend more per order** ($59.49 vs. $59.87), so the subscription program isn't lifting basket size.
- **Express shipping orders are slightly larger** than Standard ($60.48 vs. $58.46).
- **Most customers are loyal**: 3,116 have more than 10 previous purchases, 701 are returning, and only 83 are new.
- **43% of purchases used a discount**, which makes discount dependence worth watching for margins.

## Recommendations

- Give subscribers exclusive benefits that grow order value, not just sign-ups
- Use a loyalty program to move returning customers into the loyal segment
- Review the discount policy to balance sales against margin
- Feature top-rated and best-selling products in campaigns
- Target marketing at the highest-revenue age groups and Express-shipping customers

## Run it

```bash
git clone https://github.com/Rohitcvs/customer-trends-data-analysis-SQL-Python-PowerBI.git
cd customer-trends-data-analysis-SQL-Python-PowerBI
pip install pandas sqlalchemy pymysql jupyter
```

1. Create a MySQL database named `customer_behavior`.
2. Set your database credentials as environment variables (the notebook reads them, so no password is stored in the code):
   ```bash
   export MYSQL_USER=root
   export MYSQL_PASSWORD=your_password
   ```
3. Run `Customer_Shopping_Behavior_Analysis.ipynb` to clean the data and load it into MySQL.
4. Run the queries in `customer_behavior_sql_queries.sql`.

## Tech stack

Python (pandas, SQLAlchemy), MySQL, BigQuery, dbt, Power BI, Tableau, Jupyter, Excel, PowerPoint
