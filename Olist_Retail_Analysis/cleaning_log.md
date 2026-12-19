# Cleaning log: Olist project

| # | Issue found | How I found it | What I did |
| --- | --- | --- | --- |
| 1 | CSV import tool left the first column NULL for the category translation file only | `SELECT * ... LIMIT 5` after import showed NULLs in `product_category_name` | Generated an `INSERT` script from the file contents and loaded the 71 rows that way; count checked = 71 |
| 2 | I first assumed the dates were `DD-MM-YYYY` | `STR_TO_DATE` failed with "Incorrect datetime value" | Checked the real format (`YYYY-MM-DD HH:MM:SS`) with a regex test on all 5 date columns, then loaded with `NULLIF(TRIM(x), '')` so empty dates become NULL |
| 3 | Text columns could contain stray spaces or mixed case | Reviewed the load design | Applied `TRIM` to all IDs and text, `LOWER` to city and status, `UPPER` to state; zip codes padded to 5 digits with `LPAD` |
| 4 | Row counts needed to match the source | Compared table counts with the CSV line counts minus the header | All 6 tables matched (99,441 / 99,441 / 112,650 / 32,951 / 103,886 / 71) |
| 5 | 775 orders have no order items | Monthly order totals from the view added up to 98,666 instead of 99,441 | Used the `orders` table for questions about orders; kept the view for item-level questions |
| 6 | 164 canceled orders are missing from the view | View showed 461 canceled orders; `orders` table shows 625 | Same fix as above |
| 7 | 610 products have no category | `LEFT JOIN` of products to the translation table | Left as NULL in `products`; shown as `unknown` in the view |
| 8 | 2 categories are missing from the translation file (13 products) | Same `LEFT JOIN` check: `pc_gamer` (3) and `portateis_cozinha_e_preparadores_de_alimentos` (10) | Left untranslated; the view falls back to the Portuguese name |
| 9 | Early (2016) and late (September to October 2018) months have very few orders | Q5 and Q8 produced extreme percentages | Growth analysis starts in January 2017; noted in the README |
| 10 | Every product appears in at least one order | `LEFT JOIN ... IS NULL` returned no rows | No action needed |