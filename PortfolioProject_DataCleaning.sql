--CLEANING DATA IN SQL USING QUERIES

SELECT * 
FROM PortfolioProject_1.dbo.NashvilleHousing;

---------------------------------------------------------------------

--STANDARDIZE SALE DATE

--to see the rows and columns
SELECT *
FROM PortfolioProject_1.dbo.NashvilleHousing;

--Found that the column SSaleDate contain timestamp which is not required 

--So we add a new  DATE column
ALTER TABLE PortfolioProject_1.dbo.NashvilleHousing
ADD Sale_Date DATE;

--Converting the existing date in to the new date
UPDATE PortfolioProject_1.dbo.NashvilleHousing
SET Sale_Date = CONVERT(DATE,SaleDate);


--THEN WE DROP THE OLD ONE
ALTER TABLE PortfolioProject_1.dbo.NashvilleHousing
DROP COLUMN SaleDate;


----------------------------------------------------------------------------------------------

--POPULATE PROPERTY ADDRESS DATA

SELECT *
FROM PortfolioProject_1.dbo.NashvilleHousing
--WHERE PropertyAddress IS NULL
ORDER BY ParcelID;


SELECT a.ParcelID, a.PropertyAddress, b.ParcelID, b.PropertyAddress, ISNULL(a.PropertyAddress ,b.PropertyAddress)
FROM PortfolioProject_1.dbo.NashvilleHousing a
JOIN PortfolioProject_1.dbo.NashvilleHousing B
	ON a.ParcelID = b.ParcelID
	AND a.[UniqueID ] <> b.[UniqueID ]
WHERE a.PropertyAddress IS NULL;


UPDATE a
SET PropertyAddress = ISNULL(a.PropertyAddress ,b.PropertyAddress)
FROM PortfolioProject_1.dbo.NashvilleHousing a
JOIN PortfolioProject_1.dbo.NashvilleHousing B
	ON a.ParcelID = b.ParcelID
	AND a.[UniqueID ] <> b.[UniqueID ]
WHERE a.PropertyAddress IS NULL;





-------------------------------------------------------------------------------------------------------------------


--BREAKING OUT ADDRESS INTO INDIVIDUAL COLUMNS (ADDRESS, STATE, CITY)

SELECT PropertyAddress
FROM PortfolioProject_1.dbo.NashvilleHousing
--WHERE PropertyAddress IS NULL
--ORDER BY ParcelID;


ALTER TABLE PortfolioProject_1.dbo.NashvilleHousing
DROP COLUMN  Property_Split_Address, Property_Split_City; 

ALTER TABLE PortfolioProject_1.dbo.NashvilleHousing
ADD Property_Split_Address NVARCHAR(100) ;

ALTER TABLE PortfolioProject_1.dbo.NashvilleHousing
ADD Property_Split_City NVARCHAR(100) ;

SELECT 
	SUBSTRING(PropertyAddress, 1, CHARINDEX(',', PropertyAddress) -1) AS Property_Split_Address,
	SUBSTRING(PropertyAddress, CHARINDEX(',', PropertyAddress) +1, LEN(PropertyAddress)) AS Property_Split_City
FROM PortfolioProject_1.dbo.NashvilleHousing;


UPDATE PortfolioProject_1.dbo.NashvilleHousing
SET Property_Split_Address = SUBSTRING(PropertyAddress, 1, CHARINDEX(',', PropertyAddress) -1),
    Property_Split_City = SUBSTRING(PropertyAddress, CHARINDEX(',', PropertyAddress) +1, LEN(PropertyAddress));



SELECT *
FROM PortfolioProject_1.dbo.NashvilleHousing
--WHERE PropertyAddress IS NULL
--ORDER BY ParcelID;


SELECT OwnerAddress
FROM PortfolioProject_1.dbo.NashvilleHousing;


SELECT
	PARSENAME(REPLACE (OwnerAddress, ',', '.'),1) AS OwnerSplitState,
	PARSENAME(REPLACE (OwnerAddress, ',', '.'),2) AS OwnerSplitCity,
	PARSENAME(REPLACE (OwnerAddress, ',', '.'),3) AS OwnerSplitAddress
FROM PortfolioProject_1.dbo.NashvilleHousing;


ALTER TABLE PortfolioProject_1.dbo.NashvilleHousing
ADD	
	OwnerSplitState NVARCHAR (100), 
	OwnerSplitCity NVARCHAR(100), 
	OwnerSplitAddress NVARCHAR(100);

UPDATE PortfolioProject_1.dbo.NashvilleHousing
	SET OwnerSplitState = PARSENAME(REPLACE (OwnerAddress, ',', '.'),1) ,
		OwnerSplitCity = PARSENAME(REPLACE (OwnerAddress, ',', '.'),2),
		OwnerSplitAddress = PARSENAME(REPLACE (OwnerAddress, ',', '.'),3);


SELECT *
FROM PortfolioProject_1.dbo.NashvilleHousing
--WHERE PropertyAddress IS NULL
--ORDER BY ParcelID;


-------------------------------------------------------------------------------------------------------------------

--Change Y and N  to Yes And No In SoldAsVacant Column


SELECT DISTINCT(SoldAsVacant),COUNT(SoldAsVacant)
FROM PortfolioProject_1.dbo.NashvilleHousing
GROUP BY SoldAsVacant;

SELECT SoldAsVacant,
	CASE WHEN SoldAsVacant = 'Y' THEN 'YES'
		 WHEN SoldAsVacant = 'N' THEN 'NO'
		 ELSE SoldAsVacant
	END
	FROM PortfolioProject_1.dbo.NashvilleHousing;

UPDATE PortfolioProject_1.dbo.NashvilleHousing
SET SoldAsVacant = CASE WHEN SoldAsVacant = 'Y' THEN 'YES'
		 WHEN SoldAsVacant = 'N' THEN 'NO'
		 ELSE SoldAsVacant
	END;



------------------------------------------------------------------------------------------------------------------------


---REMOVE DUPLICATES


SELECT *,
 ROW_NUMBER() OVER (PARTITION BY ParcelID, PropertyAddress,Sale_Date, SalePrice, LegalReference
					ORDER BY Sale_Date)AS RN
FROM PortfolioProject_1.dbo.NashvilleHousing
;




WITH RN_CTE AS(
	SELECT *,
	 ROW_NUMBER() OVER (PARTITION BY ParcelID, PropertyAddress,Sale_Date, SalePrice, LegalReference
						ORDER BY Sale_Date)AS RN
	FROM PortfolioProject_1.dbo.NashvilleHousing
	)
DELETE 
FROM RN_CTE
WHERE RN > 1
;


-------------------------------------------------------------------------------------------------------------------------------------------------

----DELETE UNUSED COLUMNS

ALTER TABLE PortfolioProject_1.dbo.NashvilleHousing
DROP COLUMN PropertyAddress,
			OwnerAddress;

SELECT *
FROM PortfolioProject_1.dbo.NashvilleHousing;