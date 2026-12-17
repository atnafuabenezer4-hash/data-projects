--------- Data integreation in the gold layer ---------------------------
SELECT DISTINCT
ci.cst_gender,
ca.GEN,
CASE WHEN cst_gender != 'n/a' THEN cst_gender ----- CRM is the main source of the data
      ELSE COALESCE(ca.gen,'n/a')
END AS new_gen
FROM silver.crm_cust_info ci
LEFT JOIN silver.erp_CUST_AZ12 ca
ON ci.cst_key = ca.cid
LEFT JOIN silver.erp_LOC_A101 lo
ON ci.cst_key = lo.CIC
ORDER BY 1,2
CREATE VIEW gold.dimension AS 
SELECT
ROW_NUMBER() OVER (ORDER BY pn.prd_start_dt,pn.prdt_sa) Productkeys,
pn.prdt_id AS prdouct_id,
pn.prdt_sa AS product_number,
pn.cat_id AS category_id,
G.CAT AS category,
G.SUBCAT AS subcategory,
G.MAINTENANCE,
pn.prd_cost AS product_cost,
pn.prd_line AS product_line,
pn.prd_start_dt AS product_start_date
FROM silver.crm_prdt_info pn
LEFT JOIN silver.erp_PX_CAT_G1V2 G
ON G.id = pn.cat_id
WHERE prd_end_dt IS NULL ---- Filtering data
