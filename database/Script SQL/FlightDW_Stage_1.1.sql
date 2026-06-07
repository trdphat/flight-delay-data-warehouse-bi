USE [FlightDW_NDS]
GO



-- 1. Xóa bảng cũ nếu tồn tại để tạo lại từ đầu (Reset sạch sẽ)
IF OBJECT_ID('[dbo].[NDS_Flights]', 'U') IS NOT NULL
DROP TABLE [dbo].[NDS_Flights]
GO

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

-- 2. Tạo bảng mới với cấu trúc chuẩn
CREATE TABLE [dbo].[NDS_Flights](
    -- Khóa chính
	[FlightID] [int] IDENTITY(1,1) NOT NULL,
	
    -- Thông tin định danh chuyến bay
    [FlightDate] [date] NOT NULL,
	[AirlineCode] [varchar](10) NOT NULL,
	[FlightNumber] [varchar](20) NOT NULL,
	[TailNumber] [varchar](20) NULL,
	
    -- Thông tin Đường bay (Route)
    [OriginAirportCode] [varchar](10) NOT NULL,
	[DestAirportCode] [varchar](10) NOT NULL,

    -- [GIAI ĐOẠN 1]: KHỞI HÀNH (DEPARTURE)
	[ScheduledDeparture] [time](0) NULL, -- (Đã đổi sang TIME)
	[DepartureTime] [time](0) NULL,      -- (Đã đổi sang TIME)
	[DepartureDelay] [int] NULL,

    -- [GIAI ĐOẠN 2]: LĂN BÁNH RA & CẤT CÁNH (TAXI OUT & WHEELS OFF)
    [TaxiOut] [int] NULL,               -- (Mới thêm - INT)
    [WheelsOff] [time](0) NULL,         -- (Mới thêm - TIME)

    -- [GIAI ĐOẠN 3]: THỜI GIAN BAY (DURATION)
	[ScheduledTime] [int] NULL, -- Dự kiến bay (phút)
	[ElapsedTime] [int] NULL,   -- Thực tế trôi qua (phút)
	[AirTime] [int] NULL,       -- Thời gian trên không (phút)

    -- [GIAI ĐOẠN 4]: HẠ CÁNH & LĂN BÁNH VÀO (WHEELS ON & TAXI IN)
    [WheelsOn] [time](0) NULL,          -- (Mới thêm - TIME)
    [TaxiIn] [int] NULL,                -- (Mới thêm - INT)

    -- [GIAI ĐOẠN 5]: ĐẾN NƠI (ARRIVAL)
	[ScheduledArrival] [time](0) NULL,   -- (Đã đổi sang TIME)
	[ArrivalTime] [time](0) NULL,        -- (Đã đổi sang TIME)
	[ArrivalDelay] [int] NULL,

    -- Trạng thái hủy/hoãn đặc biệt
	[Cancelled] [bit] NULL,
	[CancellationReason] [char](1) NULL,
	[Diverted] [bit] NULL,

    -- Chi tiết nguyên nhân Delay (Phút)
	[AirSystemDelay] [int] NULL,
	[SecurityDelay] [int] NULL,
	[AirlineDelay] [int] NULL,
	[LateAircraftDelay] [int] NULL,
	[WeatherDelay] [int] NULL,

    -- Metadata hệ thống
	[SourceFile] [nvarchar](100) NULL,
	[CreatedDate] [datetime] NULL,
	[Source_CreatedAt] [datetime] NULL,
	[Source_ModifiedAt] [datetime] NULL,

    -- Khai báo khóa chính
    PRIMARY KEY CLUSTERED ([FlightID] ASC)
) ON [PRIMARY]
GO

-- 3. Thiết lập các giá trị mặc định (DEFAULT CONSTRAINTS)
ALTER TABLE [dbo].[NDS_Flights] ADD DEFAULT ((0)) FOR [Cancelled]
GO
ALTER TABLE [dbo].[NDS_Flights] ADD DEFAULT ((0)) FOR [Diverted]
GO
ALTER TABLE [dbo].[NDS_Flights] ADD DEFAULT ((0)) FOR [AirSystemDelay]
GO
ALTER TABLE [dbo].[NDS_Flights] ADD DEFAULT ((0)) FOR [SecurityDelay]
GO
ALTER TABLE [dbo].[NDS_Flights] ADD DEFAULT ((0)) FOR [AirlineDelay]
GO
ALTER TABLE [dbo].[NDS_Flights] ADD DEFAULT ((0)) FOR [LateAircraftDelay]
GO
ALTER TABLE [dbo].[NDS_Flights] ADD DEFAULT ((0)) FOR [WeatherDelay]
GO
ALTER TABLE [dbo].[NDS_Flights] ADD DEFAULT (getdate()) FOR [CreatedDate]
GO

-- 4. Thiết lập khóa ngoại (FOREIGN KEYS) - Giữ nguyên như cũ
-- FK tới bảng Airlines
ALTER TABLE [dbo].[NDS_Flights] WITH NOCHECK ADD CONSTRAINT [FK_Flights_Airlines] FOREIGN KEY([AirlineCode])
REFERENCES [dbo].[NDS_Airlines] ([AirlineCode])
GO
ALTER TABLE [dbo].[NDS_Flights] CHECK CONSTRAINT [FK_Flights_Airlines]
GO

-- FK tới bảng Routes
ALTER TABLE [dbo].[NDS_Flights] WITH NOCHECK ADD CONSTRAINT [FK_Flights_Routes] FOREIGN KEY([OriginAirportCode], [DestAirportCode])
REFERENCES [dbo].[NDS_Routes] ([OriginAirportCode], [DestAirportCode])
GO
ALTER TABLE [dbo].[NDS_Flights] CHECK CONSTRAINT [FK_Flights_Routes]
GO