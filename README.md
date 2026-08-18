Python
1. Load the baseline 10-product dataset into a pandas DataFrame for each SCD type (three separate 
DataFrames). 
2. Write a scd1_update(df, product_id, updates_dict) function that overwrites any given column(s) for a 
matching ProductID. Apply all 4 changes. 
3. Write a scd2_update(df, product_id, updates_dict) function that expires the current row (EndDate, 
IsCurrent) and appends a new row with the updated values. Apply all 4 changes, then print only 
currently-active rows. 
4. Write a scd3_update(df, product_id, updates_dict) function that shifts old values into "Previous" 
columns before applying the new ones. Apply all 4 changes. 
5. Print the final state of all three DataFrames side by side and write a short comment (as a Python 
comment, not printed output) explaining which DataFrame would be the correct one to use if the 
business asked: "Show me a full audit trail of every price change made this year." 
