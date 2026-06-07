

USE master;
GO
IF EXISTS (SELECT name FROM sys.databases WHERE name = N'MetaData') DROP DATABASE MetaData;
CREATE DATABASE MetaData;
GO
USE MetaData;
GO

CREATE TABLE DL_NDS (
    ID int PRIMARY KEY,
    TableName varchar(50),
    LSET datetime, -- Last Successful Execution Time
    CET datetime   -- Current Execution Time
);
-- Khởi tạo dữ liệu kiểm soát cho 4 bảng NDS
INSERT INTO DL_NDS VALUES (1, 'NDS_Airlines', '1900-01-01', GETDATE());
INSERT INTO DL_NDS VALUES (2, 'NDS_Airports', '1900-01-01', GETDATE());
INSERT INTO DL_NDS VALUES (3, 'NDS_Routes', '1900-01-01', GETDATE());
INSERT INTO DL_NDS VALUES (4, 'NDS_Flights', '1900-01-01', GETDATE());
GO

