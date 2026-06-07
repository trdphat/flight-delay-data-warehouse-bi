ALTER TABLE [FlightDW_NDS].[dbo].[NDS_Flights]
ADD 
    [Source_CreatedAt] DATETIME, -- Lưu created_at từ file
    [Source_ModifiedAt] DATETIME; -- Lưu modified_at từ file