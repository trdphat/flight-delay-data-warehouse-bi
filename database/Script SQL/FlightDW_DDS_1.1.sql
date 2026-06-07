USE [FlightDW_DDS]
GO

-- Xóa lại cho chắc (dù script kia đã xóa rồi)
IF OBJECT_ID('dbo.Fact_Flights', 'U') IS NOT NULL 
    DROP TABLE [dbo].[Fact_Flights];
GO

CREATE TABLE [dbo].[Fact_Flights](
    [FlightKey] [int] IDENTITY(1,1) NOT NULL PRIMARY KEY,
    
    -- --- CÁC KHÓA NGOẠI (DIMENSION KEYS) ---
    [DateKey] [int] NOT NULL,                 -- FK -> Dim_Date
    [AirlineKey] [int] NOT NULL,              -- FK -> Dim_Airlines
    [RouteKey] [int] NOT NULL,                -- FK -> Dim_Route
    [OriginAirportKey] [int] NOT NULL,        -- FK -> Dim_Airports
    [DestAirportKey] [int] NOT NULL,          -- FK -> Dim_Airports
    [CancellationReasonKey] [int] DEFAULT -1, -- FK -> Dim_CancellationReason (Default -1 như đã chốt)
    
    -- --- TIME KEYS (Dạng INT: 830, 1405...) ---
    [ScheduledDepTimeKey] [int] NULL, 
    [ActualDepTimeKey] [int] NULL,    
    [ScheduledArrTimeKey] [int] NULL, 
    [ActualArrTimeKey] [int] NULL,    
    [WheelsOffTimeKey] [int] NULL,    
    [WheelsOnTimeKey] [int] NULL,     

    -- --- DEGENERATE DIMENSIONS ---
    [FlightNumber] [varchar](20) NULL,
    [TailNumber] [varchar](20) NULL,

    -- --- MEASURES (SỐ ĐO) ---
    [DepDelay] [int] NULL,
    [ArrDelay] [int] NULL,
    [AirTime] [int] NULL,
    [ActualElapsedTime] [int] NULL,
    [Distance] [int] NULL,
    
    -- Ground Ops Measures
    [TaxiIn] [int] NULL,
    [TaxiOut] [int] NULL,

    -- Delay Breakdown Measures
    [CarrierDelay] [int] NULL,
    [WeatherDelay] [int] NULL,
    [NASDelay] [int] NULL,
    [SecurityDelay] [int] NULL,
    [LateAircraftDelay] [int] NULL,

    -- --- STATUS FLAGS (ĐÃ ĐỔI SANG INT) ---
    -- Để INT giúp SSAS SUM được trực tiếp (1=Có, 0=Không)
    [IsCancelled] [int] DEFAULT 0, 
    [IsDiverted] [int] DEFAULT 0,

    -- --- METADATA ---
    [SourceFile] [nvarchar](100) NULL,
    [Source_CreatedAt] [datetime] NULL,
    [Source_ModifiedAt] [datetime] NULL,
    [LoadDate] [datetime] DEFAULT GETDATE()
);
GO

PRINT '--> Đã tạo xong Fact_Flights chuẩn INT! Hệ thống DDS đã hoàn tất.';