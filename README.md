# Zomato Customer Analytics Case Study (MySQL)

## Business Problem Statement
Zomato is one of India's largest food delivery platforms, connecting millions of customers with restaurants across multiple cities. Over the last few months, leadership observed that while registered customers continue to grow, overall business performance is not improving at the expected rate:
- **Revenue growth** has become inconsistent.
- **Customer retention** appears to be declining.
- **Certain restaurant partners** are underperforming.

**Objective:** As a Data Analyst, investigate customer, restaurant, and order data using MySQL to uncover actionable insights across growth, customer retention, and operational efficiency, and provide data-driven recommendations.

## Tools & SQL Concepts Used
- **Database:** MySQL (MySQL Workbench)
- **Concepts:** `INNER JOIN`, `GROUP BY` & `HAVING`, `CASE WHEN`, Date Functions (`DATE_SUB`, `INTERVAL`, `DATE_FORMAT`), Subqueries, Aggregations (`SUM`, `COUNT`, `AVG`).

## Key Business Areas & Questions Analyzed
1. **Revenue Analysis:** Total revenue, monthly revenue trend, top revenue-contributing city, top payment mode, and Average Order Value (AOV).
2. **Customer Analysis:** Top 20 customers by revenue, revenue share from top customers, highest-value acquisition channel, and repeat customer count.
3. **Restaurant Performance:** Top revenue-generating restaurants, most-ordered restaurants, most popular cuisines, rating vs. revenue correlation, and bottom 5 restaurants.
4. **Coupon Analysis:** Coupon usage %, spending comparison (coupon vs. non-coupon users), top coupon-using city, and impact of coupons on retention.
5. **Cancellation & Refund Analysis:** Cancellation rate %, refund rate %, revenue lost due to cancellations, and restaurants with the highest cancellation rates.
6. **Customer Churn Analysis:** Total churned customers, churn rate %, highest-churn city, revenue lost due to churn, and high-value churned customers.

## Actionable Recommendations
- **Target High-Cancellation Restaurants:** Audit restaurants with high cancellation rates and bottom 5 performers to improve SLA and fulfillment reliability.
- **Win-Back Campaigns:** Run targeted retention offers for high-value churned customers in high-churn cities before they shift permanently to competitors.
- **Optimize Discounting & Acquisition:** Focus marketing budgets on high-value acquisition channels and evaluate coupon strategies to ensure they drive genuine retention rather than eroding margins.

