#question 5
#a
select p.ProductName, 
       p.UnitPrice, 
       sum(od.Quantity * (od.UnitPrice - (od.UnitPrice * od.Discount))) as total_sales
from OrderDetails od
join Products p on od.ProductID = p.ProductID
group by p.ProductName, p.UnitPrice
order by total_sales desc
limit 5;

#b
select c.CustomerID, 
       c.CompanyName, 
       c.Country, 
       sum(od.Quantity * (od.UnitPrice - (od.UnitPrice * od.Discount))) as TotalSales
from Customers c
join Orders o on c.CustomerID = o.CustomerID
join OrderDetails od on o.OrderID = od.OrderID
group by c.CustomerID, c.CompanyName, c.Country
order by TotalSales desc
limit 5;

#c
with ProductSales as (
    select c.Country, 
           p.ProductName, 
           sum(od.Quantity * (od.UnitPrice - (od.UnitPrice * od.Discount))) as TotalSales
    from Customers c
    join Orders o on c.CustomerID = o.CustomerID
    join OrderDetails od on o.OrderID = od.OrderID
    join Products p on od.ProductID = p.ProductID
    where c.Country in ('Mexico', 'Sweden', 'Canada')
    group by c.Country, p.ProductName
), RankedSales as (
    select Country, 
           ProductName, 
           TotalSales, 
           dense_rank() over (partition by Country order by TotalSales desc) as HighRank,
           dense_rank() over (partition by Country order by TotalSales asc) as LowRank
    from ProductSales
)
select Country, 
       ProductName, 
       TotalSales, 
       case 
           when HighRank <= 3 then 'Highest Selling' 
           when LowRank <= 3 then 'Lowest Selling' 
       end as SalesCategory
from RankedSales
where HighRank <= 3 or LowRank <= 3
order by Country, TotalSales desc, ProductName;


#d
with ProductSales as (
    select c.Country, 
           p.ProductName, 
           sum(od.Quantity * (od.UnitPrice - (od.UnitPrice * od.Discount))) as TotalSales
    from Customers c
    join Orders o on c.CustomerID = o.CustomerID
    join OrderDetails od on o.OrderID = od.OrderID
    join Products p on od.ProductID = p.ProductID
    where c.Country in ('Mexico', 'Sweden', 'Canada')
    group by c.Country, p.ProductName
), RankedSales as (
    select Country, 
           ProductName, 
           TotalSales, 
           dense_rank() over (partition by Country order by TotalSales desc) as HighRank,
           dense_rank() over (partition by Country order by TotalSales asc) as LowRank
    from ProductSales
), TotalCountrySales as (
    select Country, 
           sum(TotalSales) as CountryTotalSales
    from ProductSales
    group by Country
)
select rs.Country, 
       rs.ProductName, 
       rs.TotalSales, 
       tcs.CountryTotalSales, 
       round((rs.TotalSales / tcs.CountryTotalSales) * 100, 2) as SalesPercentage,
       case 
           when HighRank <= 3 then 'Highest Selling' 
           when LowRank <= 3 then 'Lowest Selling' 
       end as SalesCategory
from RankedSales rs
join TotalCountrySales tcs on rs.Country = tcs.Country
where HighRank <= 3 or LowRank <= 3
order by rs.Country, rs.TotalSales desc, rs.ProductName;

#question 6
#query 1
WITH ProductSales AS (
    SELECT z.state_name, 
           p.product_name, 
           SUM(o.total) AS product_sales
    FROM order_table_e_beauty o
    JOIN product_table_e_beauty p ON o.product_id = p.product_id
    JOIN customer_table_e_beauty c ON o.customer_id = c.customer_id  -- Join customers
    JOIN zips_city_state_population z ON c.zip = z.zip  -- Match zip codes
    GROUP BY z.state_name, p.product_name
), StateTotalSales AS (
    SELECT state_name, 
           SUM(product_sales) AS state_total_sales
    FROM ProductSales
    GROUP BY state_name
)
SELECT ps.state_name, 
       ps.product_name, 
       ps.product_sales, 
       ROUND((ps.product_sales / sts.state_total_sales) * 100, 2) AS sales_percentage
FROM ProductSales ps
JOIN StateTotalSales sts ON ps.state_name = sts.state_name
ORDER BY ps.state_name, ps.product_sales DESC, ps.product_name;

#query 2
WITH CustomerRevenue AS (
    SELECT o.customer_id, 
           CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
           SUM(o.total) AS total_revenue
    FROM order_table_e_beauty o
    JOIN customer_table_e_beauty c ON o.customer_id = c.customer_id
    GROUP BY o.customer_id, customer_name
),
Top5 AS (
    SELECT customer_id, customer_name, total_revenue
    FROM CustomerRevenue
    ORDER BY total_revenue DESC
    LIMIT 5
),
Bottom5 AS (
    SELECT customer_id, customer_name, total_revenue
    FROM CustomerRevenue
    ORDER BY total_revenue ASC
    LIMIT 5
),
Combined AS (
    SELECT * FROM Top5
    UNION ALL
    SELECT * FROM Bottom5
)
SELECT c.customer_id, 
       c.customer_name, 
       c.total_revenue, 
       GROUP_CONCAT(DISTINCT p.product_name ORDER BY p.product_name SEPARATOR ', ') AS products_bought
FROM Combined c
JOIN order_table_e_beauty o ON c.customer_id = o.customer_id
JOIN product_table_e_beauty p ON o.product_id = p.product_id
GROUP BY c.customer_id, c.customer_name, c.total_revenue
ORDER BY c.total_revenue DESC;

#query 3
WITH StateRevenue AS (
    -- total revenue per state
    SELECT z.state_name, SUM(o.total) AS state_total_revenue
    FROM order_table_e_beauty o
    JOIN customer_table_e_beauty c ON o.customer_id = c.customer_id
    JOIN zips_city_state_population z ON c.zip = z.zip
    GROUP BY z.state_name
),
BestWorstStates AS (
    -- best-selling and worst-selling states dynamically
    SELECT 
        (SELECT state_name FROM StateRevenue ORDER BY state_total_revenue DESC LIMIT 1) AS best_state,
        (SELECT state_name FROM StateRevenue ORDER BY state_total_revenue ASC LIMIT 1) AS worst_state
),
ProductSales AS (
    -- total sales per product for each state
    SELECT z.state_name, 
           p.product_name, 
           SUM(o.total) AS product_sales
    FROM order_table_e_beauty o
    JOIN product_table_e_beauty p ON o.product_id = p.product_id
    JOIN customer_table_e_beauty c ON o.customer_id = c.customer_id
    JOIN zips_city_state_population z ON c.zip = z.zip
    GROUP BY z.state_name, p.product_name
),
RankedProducts AS (
    -- Rank products within the best and worst states
    SELECT ps.state_name, 
           ps.product_name, 
           ps.product_sales,
           ROW_NUMBER() OVER (PARTITION BY ps.state_name ORDER BY ps.product_sales DESC) AS product_rank
    FROM ProductSales ps
    JOIN BestWorstStates bws ON ps.state_name IN (bws.best_state, bws.worst_state)
)
-- top 5 products for the best and worst-selling states
SELECT state_name, product_name, product_sales
FROM RankedProducts
WHERE product_rank <= 5
ORDER BY state_name, product_sales DESC;


#question 7
-- Customer table (1:M with Rental)
CREATE TABLE Customer (
    customer_id INT AUTO_INCREMENT PRIMARY KEY,
    last_name VARCHAR(255) NOT NULL,
    first_name VARCHAR(255) NOT NULL,
    email VARCHAR(255) UNIQUE NOT NULL
);

-- Create the Studio table (1:M with DVD)
CREATE TABLE Studio (
    studio_name VARCHAR(255) PRIMARY KEY,
    studio_contact VARCHAR(255) NOT NULL
);

-- Create the DVD table (1:M with Rental, M:1 with Studio)
CREATE TABLE DVD (
    dvd_id INT AUTO_INCREMENT PRIMARY KEY,
    title VARCHAR(255) NOT NULL,
    genre VARCHAR(255) NOT NULL,
    rental_price DECIMAL(10,2) NOT NULL,
    purchase_price DECIMAL(10,2) NOT NULL,
    studio_name VARCHAR(255),  -- Foreign Key to Studio
    FOREIGN KEY (studio_name) REFERENCES Studio(studio_name) ON DELETE SET NULL
);

-- Rental table (M:1 with Customer and M:1 with DVD)
CREATE TABLE Rental (
    rental_id INT AUTO_INCREMENT PRIMARY KEY,
    customer_id INT NOT NULL,
    dvd_id INT NOT NULL,
    start_date VARCHAR(255) NOT NULL,
    end_date VARCHAR(255) NOT NULL,
    FOREIGN KEY (customer_id) REFERENCES Customer(customer_id) ON DELETE CASCADE,
    FOREIGN KEY (dvd_id) REFERENCES DVD(dvd_id) ON DELETE CASCADE
);
