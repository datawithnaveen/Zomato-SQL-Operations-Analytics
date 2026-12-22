# Zomato Food Delivery Operations & Revenue Analytics (MySQL)

## Project Overview
An end-to-end SQL analytics project analyzing Zomato food delivery data to uncover revenue trends, operational bottlenecks (cancellations & refunds), coupon performance, and customer churn patterns.

## Tools & SQL Concepts Used
- **Database:** MySQL (MySQL Workbench)
- **Concepts:** `INNER JOIN`, `GROUP BY` & `HAVING`, `CASE WHEN`, Date Functions (`DATE_SUB`, `INTERVAL`, `DATE_FORMAT`), Subqueries, Aggregations (`SUM`, `COUNT`, `AVG`).

## Key Business Areas & KPIs Analyzed
1. **Revenue & Growth:** Total revenue, monthly trends, city-wise & payment-mode performance, Average Order Value (AOV).
2. **Restaurant Performance:** Top-performing restaurants and cancellation rate bottlenecks.
3. **Cancellation & Refund Analysis:** Overall cancellation rate %, revenue lost due to cancellations, and worst-performing restaurants.
4. **Coupon & Discount Strategy:** Coupon usage %, average spend comparison (coupon vs. non-coupon orders).
5. **Customer Churn (60-Day Window):** Total churned customers, churn rate %, highest-churn city, revenue lost due to churn, and top 10 high-value churned customers.

## Actionable Recommendations
- **Target High-Cancellation Restaurants:** Audit top restaurants with high cancellation rates to improve SLA and fulfillment reliability.
- **Win-Back Campaigns:** Run targeted offers for the identified high-value churned customers in high-churn cities before they permanently shift to competitors.
- **Optimize Discounting:** Focus coupons on customer retention rather than blanket discounting where AOV drops.


