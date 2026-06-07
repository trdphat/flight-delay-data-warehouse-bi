USE MASTER
GO

ALTER PROCEDURE [dbo].[USP_LoadRoutesFromStage]
AS
BEGIN
    SET NOCOUNT ON;

    -- Dùng MERGE để vừa Thêm mới (Insert) vừa Cập nhật (Update) nếu cần
    MERGE INTO [dbo].[Dim_Routes] AS Target
    USING (
        SELECT 
            f.ORIGIN_AIRPORT,
            f.DESTINATION_AIRPORT,
            MAX(TRY_CAST(f.DISTANCE AS FLOAT)) AS DISTANCE -- Lấy khoảng cách (ép kiểu cho chắc)
        FROM [Stage].[dbo].[Stage_Flights] f -- Trỏ sang DB Stage
        
        -- 🛑 LỌC SÂN BAY MA TẠI ĐÂY
        -- Chỉ lấy tuyến nào mà CẢ điểm đi và điểm đến đều có trong kho NDS
        INNER JOIN [dbo].[NDS_Airports] a1 ON f.ORIGIN_AIRPORT = a1.AirportCode
        INNER JOIN [dbo].[NDS_Airports] a2 ON f.DESTINATION_AIRPORT = a2.AirportCode
        
        WHERE f.ORIGIN_AIRPORT IS NOT NULL 
          AND f.DESTINATION_AIRPORT IS NOT NULL
        GROUP BY f.ORIGIN_AIRPORT, f.DESTINATION_AIRPORT
    ) AS Source
    ON (Target.Origin_Airport_Code = Source.ORIGIN_AIRPORT 
        AND Target.Dest_Airport_Code = Source.DESTINATION_AIRPORT)

    -- 1. Nếu đã có tuyến này rồi -> Cập nhật lại Distance (phòng khi số liệu đổi)
    WHEN MATCHED THEN
        UPDATE SET 
            Target.Distance = Source.DISTANCE,
            Target.Modified_Date = GETDATE()

    -- 2. Nếu chưa có -> Thêm mới
    WHEN NOT MATCHED BY TARGET THEN
        INSERT (
            Origin_Airport_Code,
            Dest_Airport_Code,
            Distance,
            Row_Effective_Date,
            Is_Current,
            Created_Date,
            Modified_Date
        )
        VALUES (
            Source.ORIGIN_AIRPORT,
            Source.DESTINATION_AIRPORT,
            Source.DISTANCE,
            GETDATE(), -- Row_Effective_Date
            1,         -- Is_Current
            GETDATE(), -- Created_Date
            GETDATE()  -- Modified_Date
        );
END;