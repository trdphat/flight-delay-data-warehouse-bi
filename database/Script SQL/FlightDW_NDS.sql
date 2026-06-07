-- PHẦN 2: KHỞI TẠO NDS AREA (FlightDW_NDS) - CHUẨN 3NF
-- ============================================================
USE master;
GO

IF EXISTS (SELECT name FROM sys.databases WHERE name = N'FlightDW_NDS')
BEGIN
    ALTER DATABASE FlightDW_NDS SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE FlightDW_NDS;
END
GO

CREATE DATABASE FlightDW_NDS;
GO

USE FlightDW_NDS;
GO

-- 2.1 Bảng Airlines
CREATE TABLE NDS_Airlines (
    AirlineCode VARCHAR(10) NOT NULL PRIMARY KEY,
    AirlineName NVARCHAR(255),
    CreatedDate DATETIME DEFAULT GETDATE(),
    UpdatedDate DATETIME NULL
);
GO

-- 2.2 Bảng Airports
CREATE TABLE NDS_Airports (
    AirportCode VARCHAR(10) NOT NULL PRIMARY KEY,
    AirportName NVARCHAR(255),
    City NVARCHAR(100),
    State NVARCHAR(50),
    Country NVARCHAR(50),
    Latitude FLOAT,
    Longitude FLOAT,
    CreatedDate DATETIME DEFAULT GETDATE(),
    UpdatedDate DATETIME NULL
);
GO

-- 2.3 Bảng Routes (Tách ra để đạt 3NF)
-- Chứa thông tin cố định của tuyến bay như Khoảng cách
CREATE TABLE NDS_Routes (
    OriginAirportCode VARCHAR(10) NOT NULL,
    DestAirportCode VARCHAR(10) NOT NULL,
    Distance INT NULL,
    CreatedDate DATETIME DEFAULT GETDATE(),
    
    CONSTRAINT PK_Routes PRIMARY KEY (OriginAirportCode, DestAirportCode),
    CONSTRAINT FK_Routes_Origin FOREIGN KEY (OriginAirportCode) REFERENCES NDS_Airports(AirportCode),
    CONSTRAINT FK_Routes_Dest FOREIGN KEY (DestAirportCode) REFERENCES NDS_Airports(AirportCode)
);
GO

-- 2.4 Bảng Flights (Fact Table trong mô hình NDS)
CREATE TABLE NDS_Flights (
    FlightID INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    
    -- Thông tin cơ bản
    FlightDate DATE NOT NULL,
    AirlineCode VARCHAR(10) NOT NULL,
    FlightNumber VARCHAR(20) NOT NULL,
    TailNumber VARCHAR(20) NULL,
    
    -- Lộ trình (FK tới Routes)
    OriginAirportCode VARCHAR(10) NOT NULL,
    DestAirportCode VARCHAR(10) NOT NULL,
    
    -- Thời gian & Delay (INT = phút)
    ScheduledDeparture INT NULL,
    DepartureTime INT NULL,
    DepartureDelay INT NULL,
    
    ScheduledArrival INT NULL,
    ArrivalTime INT NULL,
    ArrivalDelay INT NULL,
    
    ScheduledTime INT NULL, -- Giữ lại vì thay đổi theo từng chuyến
    ElapsedTime INT NULL,
    AirTime INT NULL,
    
    -- Trạng thái
    Cancelled BIT DEFAULT 0,
    CancellationReason CHAR(1) NULL,
    Diverted BIT DEFAULT 0,
    
    -- Chi tiết Delay
    AirSystemDelay INT DEFAULT 0,
    SecurityDelay INT DEFAULT 0,
    AirlineDelay INT DEFAULT 0,
    LateAircraftDelay INT DEFAULT 0,
    WeatherDelay INT DEFAULT 0,

    -- Audit
    SourceFile NVARCHAR(100),
    CreatedDate DATETIME DEFAULT GETDATE(),

    -- Khóa ngoại
    CONSTRAINT FK_Flights_Airlines FOREIGN KEY (AirlineCode) REFERENCES NDS_Airlines(AirlineCode),
    CONSTRAINT FK_Flights_Routes FOREIGN KEY (OriginAirportCode, DestAirportCode) 
        REFERENCES NDS_Routes (OriginAirportCode, DestAirportCode)
);
GO