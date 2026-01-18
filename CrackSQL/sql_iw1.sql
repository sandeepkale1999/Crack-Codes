--Calfus
lists the number of customers in each country, sorted high to low (Only include countries with more than 5 customers)
 
SELECT Country, COUNT(*) AS CustomerCount
FROM Customers
GROUP BY Country
HAVING COUNT(*) > 5
ORDER BY CustomerCount DESC;
