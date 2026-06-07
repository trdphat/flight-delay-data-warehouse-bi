USE [FlightDW_DDS]
GO

-- =============================================
-- PHẦN 1: DỌN DẸP (CLEAN UP)
-- =============================================
IF OBJECT_ID('dbo.Fact_Flights', 'U') IS NOT NULL DROP TABLE [dbo].[Fact_Flights];
IF OBJECT_ID('dbo.Dim_Time', 'U') IS NOT NULL DROP TABLE [dbo].[Dim_Time];
IF OBJECT_ID('dbo.Dim_Route', 'U') IS NOT NULL DROP TABLE [dbo].[Dim_Route];
GO

-- =============================================
-- PHẦN 2: TẠO & NẠP DIM_TIME (1440 dòng)
-- =============================================
CREATE TABLE [dbo].[Dim_Time](
    [TimeKey] [int] NOT NULL PRIMARY KEY, -- Key thông minh: 830 (8h30), 1405 (14h05)
    [TimeValue] [time](0) NOT NULL,       -- 08:30:00
    [Hour] [int] NOT NULL,                -- 8
    [Minute] [int] NOT NULL,              -- 30
    [TimeOfDay] [nvarchar](20) NULL,      -- Morning, Afternoon...
    [IsPeakHour] [bit] DEFAULT 0          -- 1: Cao điểm
);
GO

-- Tự động sinh dữ liệu cho Dim_Time
DECLARE @TimeWalker TIME = '00:00:00';
DECLARE @EndLoop INT = 0;

WHILE @EndLoop < 1440
BEGIN
    INSERT INTO [dbo].[Dim_Time] (
        [TimeKey], [TimeValue], [Hour], [Minute], [TimeOfDay], [IsPeakHour]
    )
    SELECT 
        -- Logic Key: Giờ * 100 + Phút (Ví dụ: 08:30 -> 830)
        (DATEPART(HOUR, @TimeWalker) * 100) + DATEPART(MINUTE, @TimeWalker),
        @TimeWalker,
        DATEPART(HOUR, @TimeWalker),
        DATEPART(MINUTE, @TimeWalker),
        -- Logic Buổi
        CASE 
            WHEN DATEPART(HOUR, @TimeWalker) BETWEEN 0 AND 5 THEN 'Night'
            WHEN DATEPART(HOUR, @TimeWalker) BETWEEN 6 AND 11 THEN 'Morning'
            WHEN DATEPART(HOUR, @TimeWalker) BETWEEN 12 AND 17 THEN 'Afternoon'
            ELSE 'Evening'
        END,
        -- Logic Giờ cao điểm
        CASE 
            WHEN DATEPART(HOUR, @TimeWalker) IN (7,8,9, 17,18,19) THEN 1 ELSE 0 
        END;

    SET @TimeWalker = DATEADD(MINUTE, 1, @TimeWalker);
    SET @EndLoop = @EndLoop + 1;
END
GO
PRINT '--> Đã tạo và nạp xong Dim_Time!'

-- =============================================
-- PHẦN 3: TẠO DIM_ROUTE (Tuyến bay)
-- =============================================
CREATE TABLE [dbo].[Dim_Route](
    [RouteKey] [int] IDENTITY(1,1) NOT NULL PRIMARY KEY,
    [OriginAirportCode] [varchar](10) NOT NULL,
    [DestAirportCode] [varchar](10) NOT NULL,
    [RouteName] [varchar](50) NULL, -- Format: SGN-HAN
    [Distance] [int] NULL,
    [Source_CreatedDate] [datetime] NULL
);
GO
PRINT '--> Đã tạo xong Dim_Route!'

-- =============================================
-- PHẦN 4: TẠO FACT_FLIGHTS (Bảng trung tâm - Đã Fix INT)
-- =============================================
CREATE TABLE [dbo].[Fact_Flights](
    [FlightKey] [int] IDENTITY(1,1) NOT NULL PRIMARY KEY,
    
    -- Foreign Keys (Dimension Keys)
    [DateKey] [int] NOT NULL,                -- Map với Dim_Date
    [AirlineKey] [int] NOT NULL,             -- Map với Dim_Airlines
    [RouteKey] [int] NOT NULL,               -- Map với Dim_Route
    [OriginAirportKey] [int] NOT NULL,       -- Map với Dim_Airports
    [DestAirportKey] [int] NOT NULL,         -- Map với Dim_Airports
    [CancellationReasonKey] [int] DEFAULT -1,-- Map với Dim_CancellationReason
    
    -- TIME KEYS (Trỏ về Dim_Time bằng con số INT: 830, 1405...)
    [ScheduledDepTimeKey] [int] NULL, 
    [ActualDepTimeKey] [int] NULL,    
    [ScheduledArrTimeKey] [int] NULL, 
    [ActualArrTimeKey] [int] NULL,    
    [WheelsOffTimeKey] [int] NULL,    
    [WheelsOnTimeKey] [int] NULL,     

    -- Degenerate Dimensions (Thông tin mô tả chuyến bay)
    [FlightNumber] [varchar](20) NULL,
    [TailNumber] [varchar](20) NULL,

    -- Measures (Chỉ số đo lường - INT)
    [DepDelay] [int] NULL,
    [ArrDelay] [int] NULL,
    [AirTime] [int] NULL,
    [ActualElapsedTime] [int] NULL,
    [Distance] [int] NULL,
    
    -- Measures MỚI (Ground Ops)
    [TaxiIn] [int] NULL,  -- Phút
    [TaxiOut] [int] NULL, -- Phút

    -- Delay Breakdown Measures
    [CarrierDelay] [int] NULL,
    [WeatherDelay] [int] NULL,
    [NASDelay] [int] NULL,
    [SecurityDelay] [int] NULL,
    [LateAircraftDelay] [int] NULL,

    -- Status Flags (ĐÃ SỬA THÀNH INT CHO CUBE)
    [IsCancelled] [int] DEFAULT 0,
    [IsDiverted] [int] DEFAULT 0,

    -- Metadata (ĐẦY ĐỦ CHO AUDIT)
    [SourceFile] [nvarchar](100) NULL,
    [Source_CreatedAt] [datetime] NULL,
    [Source_ModifiedAt] [datetime] NULL,
    [LoadDate] [datetime] DEFAULT GETDATE()
);
GO
PRINT '--> Đã tạo xong Fact_Flights (Version INT)! Sẵn sàng đổ dữ liệu.'