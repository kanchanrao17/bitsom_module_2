# Spreadsheet Answers

## Cleaning Steps
Standardized columns like merchant names by cleaning spaces & title-casing texts, normalized dates to ISO format: YYYY-MM-DD, standardized gateway regions, cleaned status values to one-words like captured/failed/chargeback based on keyword-search, extracted numeric values for risk scores, converted all regional amounts to USD using exchange rates, and further added merchant metadata, created additional flags using provided rules.

## Standardization Rules
- merchant_name: trimmed extra spaces, and changed the casing for each word via title-casing.
- status: converted to `captured`, `failed`, `chargeback` based on the text keywords.
- transaction_date: converted from DD-MM-YYYY to YYYY-MM-DD i.e. ISO format for better readability.
- risk_score: extracted numeric values from given irregular strings like score:62 and risk-41.
- gateway_region: trimmed spaces and upper-cased values to APAC, EU, or US. Defaulted values to APAC given the currencies were INR
- amount: converted to USD amount using exchange_rates.csv on transaction date and given currency.

## Lookup and Enrichment Logic
- Lookup to exchange_rates.csv using date and currency and further using currency_usd = raw_amount × usd_rate
- Lookup to merchant_master.csv using cleaned merchant name and then enriched relevant details like `merchant_id`, `account_manager`, `merchant_category`, and `default_region` for each transaction.
- For missing gateway region, used merchant's default region.

## Final Answers
- Total raw rows = 30
- Total cleaned rows = 30
- Invalid or missing rows handled = 10
- Top region by GMV = APAC
- Top merchant by captured GMV = Beta Stores
- Number of high value transactions = 7
- Number of high risk transactions = 9

## Formula Samples
- new_merchant_name = =TRIM(PROPER(merchant_name))
- new_status =IF(ISNUMBER(SEARCH("captured",F2)),"captured",
  IF(ISNUMBER(SEARCH("failed",F2)),"failed",
  IF(ISNUMBER(SEARCH("chargeback",F2)),"chargeback","NA")))
- new_risk_scores =IF(TRIM(G2)="","",--SUBSTITUTE(SUBSTITUTE(TRIM(G2),"score:",""),"risk-",""))
- new_region =IF(TRIM(H2)="","APAC",UPPER(TRIM(H2)))
- new date =TEXT(B2,"yyyy-mm-dd")
- amount_usd =D2*INDEX('[exchange_rates.csv]exchange_rates'!C:C,MATCH(1,-('[exchange_rates.csv]exchange_rates'!A:A=B2)*('[exchange_rates.csv]exchange_rates'!B:B=E2),0))
- `high_value_flag = 1 WHEN (region='APAC' AND amount_usd>5000) OR (region='EU' AND amount_usd>6000) OR (region='US' AND amount_usd>7000)`
- `high_risk_flag = 1 WHEN risk_score >= 70 OR status = 'chargeback'`
