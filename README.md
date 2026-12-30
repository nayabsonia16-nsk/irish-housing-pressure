# 🏠 Irish Housing Pressure Analysis

**Tools:** MySQL · Power BI · DAX  
**Author:** Nayab Sonia  
**Domain:** Data Analysis | Housing  
**Status:** Completed  
**Date:** December 2026

---

## 📌 Problem Statement

> *Which Irish counties face the most housing pressure, and is it driven by rising prices, rising rents, or too few new homes?*

Money and new homes are limited, so councils, housing bodies and lenders need to know where pressure is building and what is behind it. This project ranks all 26 counties of the Republic of Ireland using official data for 2019 to 2025.

**Main finding:** Dublin has the highest prices and rents, but pressure is growing fastest in Leitrim.

![Dashboard page 1: which counties are under the most pressure](page1.png)

---

## 📖 Background Research

Before the analysis, here is what published Irish research says:

|Source|What it found|
|-|-|
|[ESRI, 2016](https://www.esri.ie/node/6199)|From 2013 to 2015, house prices rose by more than 50% in South Dublin and more than 30% in Dublin, Cork and Galway cities and the Dublin commuter counties, but by less than 10% in the rest of the country|
|[ESRI, 2019](https://www.esri.ie/node/7902)|In 2018, first-time buyers in Dublin, Wicklow, Kildare and Meath would spend more than 30% of their income on mortgage repayments|
|[Central Bank of Ireland, 2016](https://www.centralbank.ie/docs/default-source/publications/economic-letters/economic-letter-vol-2016-no-13.pdf?sfvrsn=4)|A statistical model of Irish regions linked 1,000 extra homes available to rent with monthly rents about €9 to €16 lower, and €10,000 higher house prices with monthly rents about €5 to €9 higher|

**The gap:** this project looks at 2019 to 2025 and compares prices, rents and new homes together for all 26 counties.

---

## 💭 Hypotheses

Based on that research, this project tests three hypotheses:

|Hypothesis|Why it was expected|
|-|-|
|**H1:** Dublin is under the most housing pressure|Earlier research found the fastest price growth and the worst affordability in and around Dublin|
|**H2:** Prices and rents grow faster where new homes are scarcer|Earlier research linked fewer homes available to rent with higher rents|
|**H3:** Prices and rents grow at a similar pace in each county|Earlier research found that higher prices and higher rents go together|

---

## 🎯 Objectives

* Clean and combine three public datasets on house prices, rents and new homes
* Measure price growth, rent growth and new-home supply in every county
* Rank the 26 counties with one simple pressure index
* Test three hypotheses about housing pressure
* Turn the findings into recommendations in an interactive dashboard

---

## 📊 Dataset Overview

|Item|Detail|
|-|-|
|House sales imported|824,399|
|House sales after cleaning|714,031|
|Rent records imported|337,176|
|New-home records imported|2,016|
|Counties covered|26|
|Years on the dashboard|2011 to 2025|
|Years used for the ranking|2019 to 2025|

---

## 🔧 Data Cleaning Process

**Phase 1: Import**
Loaded three CSV files into MySQL and checked the row count of each one.

**Phase 2: Clean**

|Step|Sales affected|Why|
|-|-|-|
|Removed sales not at full market price|41,949|They don't show what homes really cost|
|Removed sales after 2025|53,364|2026 was not a full year|
|Removed the cheapest 1% and dearest 1% of each year|15,055|Extreme prices distort averages|
|Added 13.5% VAT to homes listed without it|125,717|So that all prices compare fairly|

I also converted text into dates and numbers, and joined 31 local councils into 26 counties.

**Phase 3: Check**
Counted the rows after every step, and confirmed that all 26 counties appear in all three datasets.

---

## 🧮 How the Pressure Index Works

1. Rank each county from 1 (most pressure) to 26 on price growth, rent growth and homes sold per new home
2. Add the three ranks together, with equal weight
3. Scale the total from 0 to 100, where 100 is the most pressure

---

## 📈 Key Measures

|Measure, 2019 to 2025|Leitrim|Dublin|Average of 26 counties|
|-|-|-|-|
|House price growth|97%|37%|63%|
|Rent growth|78%|27%|55%|
|Homes sold per new home built|6.6|1.9|2.8|
|Pressure index (0 to 100)|99|7|50|
|Rank out of 26|1st|25th||

---

## 🔍 Key Findings

### The five most pressured counties, and Dublin

|Rank|County|Price growth|Rent growth|Homes sold per new home|Index|
|-|-|-|-|-|-|
|1|Leitrim|97%|78%|6.6|99|
|2|Cavan|73%|70%|3.6|88|
|3|Roscommon|72%|70%|4.1|84|
|4|Sligo|77%|53%|4.3|75|
|5|Longford|60%|79%|3.7|73|
|25|Dublin|37%|27%|1.9|7|

### What is driving it?

* **Leitrim:** high on all three signs
* **Longford:** mainly rents, which grew faster than in any other county
* **Sligo:** more about prices and few new homes, as its rent growth ranked only 17th

![Dashboard page 2: what is driving the pressure](page2.png)

---

## 🧪 Hypothesis Results

### H1: Dublin is under the most housing pressure

**Result: Not supported**

* Dublin had the highest average price (about €555,000) and rent (about €2,159 a month) in 2025
* It ranked 25th of 26, because both grew more slowly there than in any other county

### H2: Prices and rents grow faster where new homes are scarcer

**Result: Supported**

* In the 13 counties where new homes are scarcest, prices rose 69.5% and rents 64.0% on average
* In the other 13 counties, prices rose 57.1% and rents 45.4%
* This shows a link. It does not prove that scarce new homes caused the growth

### H3: Prices and rents grow at a similar pace in each county

**Result: Partly supported**

* In 18 of the 26 counties, price growth and rent growth were within 10 percentage points of each other
* In the other 8 they were further apart. In Sligo, prices rose 77% but rents rose 53%. In Longford, rents rose 79% but prices rose 60%

---

## 📋 Recommendations

|**Finding**|**Recommendation**|**Who could act**|
|-|-|-|
|Leitrim is under the most pressure|Prioritise new homes there|Councils and housing bodies|
|Longford has the fastest rent growth|Focus on rental homes|Councils and housing bodies|
|Sligo's prices grew much faster than its rents|Focus on homes to buy|Councils and builders|
|Dublin is dearest but growing slowest|Track growth in every county, not only Dublin|Lenders and investors|

![Dashboard page 4: findings and recommendations](page4.png)

---

## ⚠️ Limits

* The index measures how fast pressure is growing, not whether people can afford a home
* It does not prove why pressure is growing. Population, migration and income are not included
* Small counties swing more from year to year. Leitrim had 415 sales in 2025
* Leitrim's rents may be cooling. The [RTB Rent Index](https://rtb.ie/wp-content/uploads/2026/05/RTB-Rent-Index-Q4-2025.pdf) shows its rents for new tenancies were 4.6% lower in Q4 2025 than a year earlier, based on only 43 tenancies
* New homes use 13.5% VAT throughout, although the rate for new apartments fell to 9% on 8 October 2025. Testing 9% on all new homes sold from that date did not change Leitrim's or Dublin's rank
* Average prices do not adjust for the size or type of home sold
* Northern Ireland is not included, because these sources cover only the Republic

---

## 📁 Dashboard Pages

1. **Where:** a map and ranking of the most pressured counties
2. **Why:** prices, rents and new homes compared
3. **Explore:** price, rent and building history for any county
4. **Next steps:** findings, recommendations and limits

![Dashboard page 3: explore any county](page3.png)

---

## 🛠️ Tools and Techniques

|**Area**|Detail|
|-|-|
|**Data cleaning**|MySQL: type conversion, filtering, removing extreme prices|
|**Analysis**|MySQL: joins, views, and window functions (`LAG`, `RANK`, `PERCENT_RANK`)|
|**Dashboard**|Power BI: DAX measures, custom county map, page navigation|
|**Reporting**|Written report with findings and recommendations|

---

## 🚀 How to Use

1. Open `housing_dashboard.pdf` for a quick look, with no software needed
2. Open `housing_dashboard.pbix` in Power BI Desktop to use the interactive version
3. Read `project_report.pdf` for the full method and findings
4. To run the analysis again, download the raw data from the sources below and run `housing_project.sql`

|File|What it is|
|-|-|
|`housing_project.sql`|Import, cleaning and analysis|
|`housing_dashboard.pbix`|Interactive dashboard|
|`housing_dashboard.pdf`|All four dashboard pages|
|`project_report.pdf`|Full written report|
|`dashboard.csv`|Yearly results by county|
|`pressure.csv`|Ranking of the 26 counties|

---

## 📚 Data Sources

* [Residential Property Price Register](https://www.propertypriceregister.ie): house sales
* [Central Statistics Office](https://www.cso.ie), table RIA02: average monthly rents from the Residential Tenancies Board
* [Central Statistics Office](https://www.cso.ie), table NDQ05: new homes completed

---

## 🔗 Connect

**Nayab Sonia**  
MSc Business Analytics | University of Limerick  
[LinkedIn](https://www.linkedin.com/in/nayab-sonia-b49576202/)
