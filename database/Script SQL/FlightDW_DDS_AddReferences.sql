/* SCRIPT BỔ SUNG KHÓA NGOẠI (FOREIGN KEYS) CHO DATA WAREHOUSE FLIGHTS
   Author: Thư ký Gemini
   Date: 2026-01-09
   Note: Đảm bảo dữ liệu trong Fact_Flights không có giá trị "mồ côi" (không tồn tại trong Dim) trước khi chạy.
*/

USE [FlightDW_DDS]; 
GO

-- 1. Liên kết với Dim_Date
ALTER TABLE Fact_Flights
ADD CONSTRAINT FK_FactFlights_DimDate
FOREIGN KEY (DateKey) REFERENCES Dim_Date(DateKey);
GO

-- 2. Liên kết với Dim_Airlines
ALTER TABLE Fact_Flights
ADD CONSTRAINT FK_FactFlights_DimAirlines
FOREIGN KEY (AirlineKey) REFERENCES Dim_Airlines(AirlineKey);
GO

-- 3. Liên kết với Dim_Route
ALTER TABLE Fact_Flights
ADD CONSTRAINT FK_FactFlights_DimRoute
FOREIGN KEY (RouteKey) REFERENCES Dim_Route(RouteKey);
GO

-- 4. Liên kết với Dim_Airports (Sân bay đi)
ALTER TABLE Fact_Flights
ADD CONSTRAINT FK_FactFlights_DimAirports_Origin
FOREIGN KEY (OriginAirportKey) REFERENCES Dim_Airports(AirportKey);
GO

-- 5. Liên kết với Dim_Airports (Sân bay đến)
ALTER TABLE Fact_Flights
ADD CONSTRAINT FK_FactFlights_DimAirports_Dest
FOREIGN KEY (DestAirportKey) REFERENCES Dim_Airports(AirportKey);
GO

-- 6. Liên kết với Dim_CancellationReason
ALTER TABLE Fact_Flights
ADD CONSTRAINT FK_FactFlights_DimCancellationReason
FOREIGN KEY (CancellationReasonKey) REFERENCES Dim_CancellationReason(CancellationReasonKey);
GO

-- 7. Liên kết với Dim_Time (Cho tất cả các cột mốc thời gian)
-- Lưu ý: Kiểm tra kỹ nếu có giá trị NULL hoặc -1 (Unknown) trong dữ liệu thời gian

-- Giờ khởi hành dự kiến
ALTER TABLE Fact_Flights
ADD CONSTRAINT FK_FactFlights_DimTime_ScheduledDep
FOREIGN KEY (ScheduledDepTimeKey) REFERENCES Dim_Time(TimeKey);
GO

-- Giờ khởi hành thực tế
ALTER TABLE Fact_Flights
ADD CONSTRAINT FK_FactFlights_DimTime_ActualDep
FOREIGN KEY (ActualDepTimeKey) REFERENCES Dim_Time(TimeKey);
GO

-- Giờ đến dự kiến
ALTER TABLE Fact_Flights
ADD CONSTRAINT FK_FactFlights_DimTime_ScheduledArr
FOREIGN KEY (ScheduledArrTimeKey) REFERENCES Dim_Time(TimeKey);
GO

-- Giờ đến thực tế
ALTER TABLE Fact_Flights
ADD CONSTRAINT FK_FactFlights_DimTime_ActualArr
FOREIGN KEY (ActualArrTimeKey) REFERENCES Dim_Time(TimeKey);
GO

-- Giờ Wheels Off
ALTER TABLE Fact_Flights
ADD CONSTRAINT FK_FactFlights_DimTime_WheelsOff
FOREIGN KEY (WheelsOffTimeKey) REFERENCES Dim_Time(TimeKey);
GO

-- Giờ Wheels On
ALTER TABLE Fact_Flights
ADD CONSTRAINT FK_FactFlights_DimTime_WheelsOn
FOREIGN KEY (WheelsOnTimeKey) REFERENCES Dim_Time(TimeKey);
GO