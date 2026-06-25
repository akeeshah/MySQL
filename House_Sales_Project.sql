CREATE DATABASE HOUSE_PROPERTY_SALES;

USE HOUSE_PROPERTY_SALES;

CREATE TABLE MA_LGA (
	SALEDATE DATE NOT NULL,
    MA INT(10),
    TYPE VARCHAR(50),
    BEDROOMS INT(5)
);

CREATE TABLE RAW_SALES (
	DATESOLD datetime NOT NULL,
    POSTCODE INT(10) NOT NULL,
    PRICE INT(10) NOT NULL,
    PROPERTY VARCHAR(15),
    BEDROOMS INT(5)
);

LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/MA_LGA.CSV'
INTO TABLE MA_LGA
CHARACTER SET LATIN1
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS
(
    @SALEDATE_str,
    MA, 
    TYPE, 
    BEDROOMS
)
SET 
    SALEDATE = STR_TO_DATE(@saledate_str, '%d/%m/%Y');
  
LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/RAW_SALES.CSV'
INTO TABLE RAW_SALES
CHARACTER SET LATIN1
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS
(
    @DATESOLD_str,
    POSTCODE, 
    PRICE, 
    PROPERTY,
    BEDROOMS
)
SET 
    DATESOLD = STR_TO_DATE(@DATESOLD_str, '%Y-%m-%d %H:%i:%s');
    
SELECT * FROM MA_LGA;

SELECT * FROM RAW_SALES;


/*--------------------------------------------------------FOR RAW_SALES--------------------------------------------------------------------------------*/

/* 1.Calculate the total number of sales recorded in the dataset.*/
SELECT COUNT(*) AS TOTAL_SALES FROM RAW_SALES;


/* 2.Determine the highest, lowest, and average sale price across all transactions.*/
SELECT MAX(PRICE) AS MAX_SALES_PRICE , MIN(PRICE) AS MIN_SALES_PRICE, AVG(PRICE) AS AVERAGE_SALES_PRICE FROM RAW_SALES;


/* 3.Count the number of sales for each distinct propertyType.*/
SELECT * FROM RAW_SALES;
SELECT PROPERTY, COUNT(PROPERTY) FROM RAW_SALES GROUP BY PROPERTY;


/* 4.Find the top 10 postcodes based on the total number of sales, ordered descending.*/
SELECT POSTCODE, COUNT(POSTCODE) AS TOTAL_SALES FROM RAW_SALES GROUP BY POSTCODE ORDER BY TOTAL_SALES DESC LIMIT 10;


/* 5.Calculate the average sale price for each unique combination of propertyType and bedrooms.*/
SELECT * FROM RAW_SALES;
SELECT PROPERTY, BEDROOMS, AVG(PRICE) AS AVERAGE_PRICE FROM RAW_SALES GROUP BY PROPERTY, BEDROOMS;

/* 6.List all sales records where the price is greater than the overall average sale price.*/
SELECT * FROM RAW_SALES WHERE PRICE > (SELECT AVG(PRICE) FROM RAW_SALES) ORDER BY PRICE DESC;

/* 7.Calculate the total sales value (sum of price) for each calendar year.*/
SELECT YEAR(DATESOLD) AS YEAR, SUM(PRICE) AS TOTAL_SALES FROM RAW_SALES GROUP BY YEAR;

/* 8.Find the day of the week (e.g., 'Monday', 'Tuesday') that has the highest volume of sales.*/
SELECT DAYNAME(DATESOLD) AS DAY, SUM(PRICE) AS TOTAL_SALES FROM RAW_SALES GROUP BY DAY ORDER BY TOTAL_SALES DESC LIMIT 1;


/* 9.Identify the 5 most expensive sales and display their datesold, postcode, and propertyType.*/
SELECT * FROM RAW_SALES;
SELECT *, RANK() OVER (ORDER BY PRICE DESC) AS RANK_OF_SALE FROM RAW_SALES LIMIT 5; 

/*10. Rank each sale by price within its respective propertyType and bedrooms combination.*/
SELECT *, RANK() OVER (PARTITION BY PROPERTY ORDER BY BEDROOMS DESC, PRICE DESC) AS RANK_BY_PROPERTY FROM RAW_SALES;

/*11. Find all sales that occurred on a weekend (Saturday or Sunday).*/
SELECT *, DAYNAME(DATESOLD) AS DAY FROM RAW_SALES WHERE DAYNAME(DATESOLD)= "SATURDAY" OR DAYNAME(DATESOLD)= "SUNDAY" ORDER BY DAY, PRICE DESC ;

/*12. Calculate the total number of sales and the average price for each month (YYYY-MM) in the dataset.*/
SELECT DATE_FORMAT(DATESOLD, '%Y-%m') AS MONTH, SUM(PRICE) AS TOTAL_SALES FROM RAW_SALES GROUP BY MONTH ORDER BY MONTH ASC;


/*--------------------------------------------------------FOR MA_LGA--------------------------------------------------------------------------------*/

/* 1. Find the overall maximum MA (Median Price) recorded in the dataset.*/
SELECT COUNT(MA) FROM MA_LGA;
SELECT *, RANK() OVER(ORDER BY MA DESC) FROM MA_LGA;
SELECT * FROM (SELECT *, RANK() OVER(ORDER BY MA DESC) AS RANK_BY_MA FROM MA_LGA) AS RANK_TBL 
	WHERE RANK_BY_MA = (SELECT COUNT(MA) FROM MA_LGA)/2 OR RANK_BY_MA = (SELECT COUNT(MA)+1 FROM MA_LGA)/2;

/* 2. Calculate the average MA for 'unit' properties.*/
SELECT * FROM MA_LGA;
SELECT  AVG(MA) AS AVERAGE FROM MA_LGA WHERE TYPE='UNIT';

/* 3. List the total number of distinct saledate present in the data.*/
SELECT COUNT(DISTINCT(SALEDATE)) AS DISTINCT_SALEDATES FROM MA_LGA;


/* 4. Display the Average Price (MA) trend over time for 3-bedroom 'house' properties, ordered by saledate.*/
SELECT YEAR(SALEDATE) AS YEAR, AVG(MA) AS AVERAGE FROM MA_LGA WHERE BEDROOMS = 3 AND TYPE ='HOUSE' GROUP BY YEAR;


/* 5. Find the earliest and latest saledate for each combination of type and bedrooms.*/
SELECT TYPE, BEDROOMS, MIN(SALEDATE) AS EARLIEST_DATE, MAX(SALEDATE) AS LATEST_DATE FROM MA_LGA GROUP BY TYPE, BEDROOMS ORDER BY TYPE, BEDROOMS;

/* 6. Find average MA for the type and bedrooms combination.*/
SELECT TYPE, BEDROOMS, AVG(MA) AS AVERAGE FROM MA_LGA GROUP BY TYPE, BEDROOMS ORDER BY TYPE, BEDROOMS;

/* 7. Rank the bedrooms categories based on their MA.*/
SELECT TYPE, BEDROOMS, MA, RANK() OVER (PARTITION BY TYPE,BEDROOMS ORDER BY MA DESC) AS RANKING FROM MA_LGA;

/* 8. Determine the average MA for each year each type of property.*/
SELECT YEAR(SALEDATE) AS YEAR, TYPE, AVG(MA) AS AVERAGE FROM MA_LGA GROUP BY YEAR, TYPE ORDER BY YEAR, TYPE;