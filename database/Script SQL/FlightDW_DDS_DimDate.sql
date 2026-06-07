USE [FlightDW_DDS]
GO

-- Xóa dữ liệu cũ
TRUNCATE TABLE [dbo].[Dim_Date];

-- Script sinh ngày tự động
DECLARE @StartDate DATE = '2000-01-01';
DECLARE @EndDate DATE = '2050-12-31'; 

WHILE @StartDate <= @EndDate
BEGIN
    INSERT INTO [dbo].[Dim_Date] (
        [DateKey], 
        [FullDate], 
        [Year], 
        [Quarter], 
        [Month], 
        [MonthName], 
        [DayOfMonth], 
        [DayOfWeek], 
        [DayName], 
        [IsWeekend]
    )
    SELECT 
        CAST(CONVERT(VARCHAR(8), @StartDate, 112) AS INT), -- Key: 20200101
        @StartDate,
        YEAR(@StartDate),
        DATEPART(QUARTER, @StartDate),
        MONTH(@StartDate),
        DATENAME(MONTH, @StartDate),
        DAY(@StartDate),
        DATEPART(WEEKDAY, @StartDate),
        DATENAME(WEEKDAY, @StartDate),
        CASE WHEN DATEPART(WEEKDAY, @StartDate) IN (1, 7) THEN 1 ELSE 0 END; -- 1=CN, 7=Thứ 7

    SET @StartDate = DATEADD(DAY, 1, @StartDate);
END
GO