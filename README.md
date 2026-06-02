# Superstore Sales And Logistics Analysis 

## Overview

This project analyses a Superstore dataset using **MySQL**. The main goal was to understand both sales performance and how efficiently the business handles its shipping, especially whether it meets its "Same Day" delivery promises.

## What I solved
My biggest hurdle was the data quality as the dates were imported in a `DD/MM/YYYY` format, which meant I had to standardise everything before the analysis could begin.
I also made sure to conduct a full audit to check for any missing values, this was to ensure the results would be reliable.

## Key Insights & Findings
* **Shipping Reliability:** The store is quite efficient overall as it maintains a **95.54% success rate** for "Same Day" shipping orders.
* **Main issue:** Around 4.5% of "Same Day" orders slip to the next day. These delays are primarily localised in the **West Region** within the **Office Supplies** category.
* **Customer Loyalty:** I identified a group of frequent customers who have ordered more than five times. These customers are likely important for long-term revenue stability.
* **Sales Patterns:** A high number of sales are coming from certain regions and categories, with some areas clearly outperforming others. 

## How this helps
By identifying exactly where the shipping delays occur, the business will now be able to look into any warehouse issues in the West Region. It also shows an opportunity to focus more on repeat customers.

## Tools Used
- MySQL
- DBeaver
