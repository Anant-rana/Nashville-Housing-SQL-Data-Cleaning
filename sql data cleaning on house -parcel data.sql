SELECT TOP (1000) [UniqueID ]
      ,[ParcelID]
      ,[LandUse]
      ,[PropertyAddress]
      ,[SaleDate]
      ,[SalePrice]
      ,[LegalReference]
      ,[SoldAsVacant]
      ,[OwnerName]
      ,[OwnerAddress]
      ,[Acreage]
      ,[TaxDistrict]
      ,[LandValue]
      ,[BuildingValue]
      ,[TotalValue]
      ,[YearBuilt]
      ,[Bedrooms]
      ,[FullBath]
      ,[HalfBath]
      ,[SaleDateConverted]
  FROM [PortfolioProject].[dbo].[NashvilleHousing]

  ------------------------------------------------------------------
  -- çleaning up the data
  select * 
  from [PortfolioProject].[dbo].[NashvilleHousing]

  -----------------------------------------------------------
  -- standardizing the date format
  select SaleDate, convert(date, SaleDate)
  as SaleDateConverted 
  from [PortfolioProject].[dbo].[NashvilleHousing]



 IF EXISTS (
    SELECT 1 
    FROM sys.columns 
    WHERE Name = 'SaleDateConverted'
      AND Object_ID = Object_ID('NashvilleHousing')
)
BEGIN
    ALTER TABLE NashvilleHousing 
    DROP COLUMN SaleDateConverted;
END;

alter table NashvilleHousing
add SaleDateConverted date;

  update NashvilleHousing
  set SaleDateConverted = convert(date, SaleDate)
--------------------------------------------------------
--populate property address
select *
from [PortfolioProject].[dbo].[NashvilleHousing]
--where PropertyAddress is null
order by ParcelID

select a.ParcelID, a.PropertyAddress,b.ParcelID, b.PropertyAddress,isnull(a.PropertyAddress,b.PropertyAddress)
from [PortfolioProject].[dbo].[NashvilleHousing] a
join [PortfolioProject].[dbo].[NashvilleHousing] b
 on a.ParcelID = b.ParcelID
 and a.[UniqueID ]!= b.[UniqueID ]
where a.PropertyAddress is null

Update a
set PropertyAddress = isnull(a.PropertyAddress,b.PropertyAddress)
from [PortfolioProject].[dbo].[NashvilleHousing] a
join [PortfolioProject].[dbo].[NashvilleHousing] b
 on a.ParcelID = b.ParcelID
 and a.[UniqueID ]!= b.[UniqueID ]
where a.PropertyAddress is null

---------------------------------------------------------------------------------------------
--breaking out address into individual columns( Address,City,State)

select PropertyAddress
from PortfolioProject.dbo.NashvilleHousing

select substring(PropertyAddress,1,charindex(',',PropertyAddress)-1) as address
,substring(PropertyAddress,charindex(',',PropertyAddress)+1,len(PropertyAddress)) as city
from NashvilleHousing

alter table NashvilleHousing
add PropertysplitAddress varchar(255);

  update NashvilleHousing
  set PropertysplitAddress = substring(PropertyAddress,1,charindex(',',PropertyAddress)-1)

alter table NashvilleHousing
add Propertysplitcity varchar(255);

update NashvilleHousing
  set Propertysplitcity =substring(PropertyAddress,charindex(',',PropertyAddress)+1,len(PropertyAddress))

  select owneraddress
  from PortfolioProject..NashvilleHousing;

select 
PARSENAME(replace(OwnerAddress,',','.'),3) as OwnerStreet,
PARSENAME(replace(OwnerAddress,',','.'),2) as OwnerCity,
PARSENAME(replace(OwnerAddress,',','.'),1) as OwnerState
from PortfolioProject..NashvilleHousing;

alter table NashvilleHousing
add OwnerSplitAddress varchar(255);

  update NashvilleHousing
  set OwnerSplitAddress = PARSENAME(replace(OwnerAddress,',','.'),3)

  alter table NashvilleHousing
add OwnerSplitcity varchar(255);

  update NashvilleHousing
  set OwnerSplitCity = PARSENAME(replace(OwnerAddress,',','.'),2)


alter table NashvilleHousing
add OwnerSplitstate varchar(255);

  update NashvilleHousing
  set OwnerSplitState = PARSENAME(replace(OwnerAddress,',','.'),1)

  ----------------------------------------------------------------
  --change y and n to yes and no in "sold as vacant" field
select distinct(SoldAsVacant),count(soldasvacant)
from NashvilleHousing
group by SoldAsVacant
order by SoldAsVacant

select SoldAsVacant,
case when soldasvacant = 'Y' then 'Yes'
     when soldasvacant = 'N' then 'No'
     else soldasvacant
     end 
from NashvilleHousing
group by SoldAsVacant

update NashvilleHousing
set SoldAsVacant = case when soldasvacant = 'Y' then 'Yes'
     when soldasvacant = 'N' then 'No'
     else soldasvacant
     end

--------------------------------------
--remove duplicates
with RowNumberCTE as (
select *,
ROW_NUMBER() over(
partition by parcelid,
propertyaddress,
saledate, 
saleprice,
legalreference
order by UniqueID) row_num
from NashvilleHousing
--order by parcelid
)select * from RowNumberCTE
where row_num > 1

with RowNumberCTE as (
select *,
ROW_NUMBER() over(
partition by parcelid,
propertyaddress,
saledate, 
saleprice,
legalreference
order by UniqueID) row_num
from NashvilleHousing
--order by parcelid
)delete from RowNumberCTE
where row_num > 1

-------------------------------------------------
--delete unused columns

select * 
from NashvilleHousing

alter table NashvilleHousing
drop column owneraddress,taxdistrict,propertyaddress

alter table NashvilleHousing
drop column SaleDate


select * from NashvilleHousing
