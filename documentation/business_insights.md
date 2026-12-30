# E-commerce Business Analysis — Findings and Recommendations

**Analyst:** Aman Yadav  
**Tool:** MySQL 8.0 / MySQL Workbench  
**Dataset:** [Olist Brazilian E-Commerce Public Dataset](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce), 2016–2018

## Executive summary

The analysis covers 99,441 orders across six imported tables. Delivered orders generated BRL 13,221,498.11 in gross merchandise value (GMV), with an average merchandise order value of BRL 137.04. Sales are concentrated in a few states, repeat purchasing is limited within the observed period, and delivery performance varies geographically. These findings identify opportunities for customer retention, targeted merchandising and logistics improvement.

## Key performance indicators

| Metric | Result | Source query |
|---|---:|---|
| Total orders | 99,441 | Exploration |
| Delivered orders | 96,478 (97.02% of all orders) | Q2 |
| Delivered GMV (excluding freight) | BRL 13,221,498.11 | Q1 |
| Average delivered merchandise order value | BRL 137.04 | Q3 |
| Cancellation rate | 0.63% | Q4 |
| Unique customers with delivered orders | 93,358 | Q2 |
| Repeat customers | 2,801 (3.00%) | Q11 |
| Average time to second delivered purchase among repeat customers | 81.20 days | Q17 |
| On-time delivery rate among orders with valid dates | 93.23% (89,936 / 96,470) | Q18, aggregated across states |

## Business insights and recommendations

### 1. Order performance and merchandising

**Finding:** The marketplace recorded BRL 13.22 million in delivered GMV across 96,478 delivered orders. Average merchandise order value was BRL 137.04; 625 orders were canceled.

**Implication:** Merchandise order value provides a baseline to evaluate basket-building initiatives, while order status counts help identify fulfilment problems.

**Recommendation:** Test relevant product bundles and cross-selling offers against the baseline AOV, monitoring conversion and contribution margin where cost data is available. Investigate cancellation and unavailable-order reasons separately rather than treating every undelivered order as a cancellation.

### 2. Leading product categories

**Finding:** Health and beauty (BRL 1,233,131.72), watches and gifts (BRL 1,166,176.98), and bed, bath and table (BRL 1,023,434.76) were the three largest categories by delivered GMV. Together they accounted for approximately 25.89% of delivered GMV.

**Implication:** These categories represent important merchandise demand, while GMV alone does not establish profitability.

**Recommendation:** Prioritize availability monitoring and targeted merchandising in leading categories. Evaluate promotions using margins, conversion and stock availability before allocating additional budget.

### 3. Geographic concentration

**Finding:** Sao Paulo (SP) generated BRL 5,067,633.16 in GMV (38.33% of total) from 40,501 delivered orders. Rio de Janeiro (RJ) and Minas Gerais (MG) generated BRL 1,759,651.13 and BRL 1,552,481.83 respectively. The three states together contributed approximately 63.38% of delivered GMV.

**Implication:** A large share of observed merchandise demand is concentrated in these markets.

**Recommendation:** Focus service reliability and capacity planning in high-volume states, while testing expansion opportunities in smaller markets using local cost and demand evidence.

### 4. Customer retention

**Finding:** Only 2,801 of 93,358 delivered-order customers (3.00%) placed more than one delivered order within the observed dataset. Among repeat customers, the mean interval between the first and second delivered purchases was 81.20 days.

**Implication:** Repeat purchases are infrequent in the observed period; the figure is not a lifetime retention or churn rate because customers have unequal observation windows.

**Recommendation:** Test post-purchase engagement and relevant product recommendations before the observed average repeat-purchase interval. Use cohort-based repeat rates over equal follow-up windows to assess effectiveness.

### 5. Seasonal sales variation

**Finding:** In 2017, November generated BRL 987,765.37 in delivered GMV by purchase month, up 52.37% from October. December fell 26.50% to BRL 726,033.19.

**Implication:** The November increase highlights a potential seasonal demand peak, but its cause cannot be determined from sales transactions alone.

**Recommendation:** Plan inventory and fulfilment capacity ahead of historically high-demand months, and investigate campaign, pricing and stock data to explain the growth. Validate seasonal patterns with additional years before forecasting.

### 6. Customer value segmentation

| Segment (delivered merchandise spend) | Customers | GMV (BRL) | Average spend (BRL) |
|---|---:|---:|---:|
| High (500 or more) | 3,634 | 3,375,120.72 | 928.76 |
| Medium (100 to below 500) | 36,258 | 6,990,620.08 | 192.80 |
| Low (below 100) | 53,466 | 2,855,757.31 | 53.41 |

**Finding:** High-value customers were 3.89% of observed delivered-order customers but contributed 25.53% of delivered GMV. The medium-value segment generated 52.87% of GMV.

**Implication:** Different customer groups may benefit from different engagement strategies.

**Recommendation:** Test loyalty benefits for high-value customers, personalized cross-selling for medium-value customers, and low-cost second-purchase campaigns for low-value customers. Evaluate incremental sales and margins before expanding these programs.

### 7. Delivery performance

**Finding:** Across 96,470 delivered orders with valid actual and estimated dates, 89,936 (93.23%) were on time. SP recorded 1,820 late deliveries (95.51% on time); RJ recorded 1,495 late deliveries (87.89% on time). Alagoas (AL) had a lower on-time rate of 78.59% but only 397 valid deliveries.

**Implication:** Both lateness rate and order volume matter when deciding where to investigate service issues.

**Recommendation:** Prioritize investigation of delays in SP and RJ because of their high absolute late-delivery counts. Investigate lower-rate smaller markets such as AL separately. Examine carrier, seller, dispatch and route-level factors before attributing delays to a particular cause.

## Data quality and scope

- GMV is the sum of merchandise prices for delivered orders, excluding freight; it is not marketplace net revenue or profit.
- AOV uses distinct delivered orders represented in order items as its denominator.
- The 610 products with missing category names were retained under an Unknown category rather than deleted. Unavailable English translations retain the original category label.
- Eight delivered orders with missing actual delivery dates were excluded only from delivery-date metrics. No delivery dates were fabricated.
- Nine zero-value payment records were retained; a zero payment record does not necessarily imply a zero-value order.
- The 2017 monthly comparison uses purchase month. The full dataset contains sparse boundary months and a missing calendar month, so Q13 and Q14 restrict the analysis to 2017.
- Customer segmentation thresholds are analytical choices, not established industry benchmarks. The final SQL uses inclusive lower bounds (>= 500 and >= 100).
- Findings are descriptive and recommendations are hypotheses to test, not proven causal relationships or measured improvements.

## Validation

The three customer segments reconcile to 93,358 customers and BRL 13,221,498.11 in GMV. Repeat customer counts agree across Q11 and Q17 (2,801). The delivery-date analysis reconciles to 96,478 delivered orders less eight missing delivery dates. Figures are based on the analyst's MySQL result grids; state and category shares are calculated from those reported outputs.
