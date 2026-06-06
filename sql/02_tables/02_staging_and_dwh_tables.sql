CREATE TABLE stg.car_sales_raw (
    src_row_id BIGINT IDENTITY(1,1) PRIMARY KEY,
    [year] INT NULL,
    make NVARCHAR(100) NULL,
    model NVARCHAR(100) NULL,
    trim NVARCHAR(100) NULL,
    body NVARCHAR(100) NULL,
    transmission NVARCHAR(100) NULL,
    vin NVARCHAR(64) NULL,
    [state] NVARCHAR(10) NULL,
    [condition] DECIMAL(10,2) NULL,
    odometer INT NULL,
    color NVARCHAR(50) NULL,
    interior NVARCHAR(50) NULL,
    seller NVARCHAR(200) NULL,
    mmr DECIMAL(18,2) NULL,
    sellingprice DECIMAL(18,2) NULL,
    saledate DATETIME2(0) NULL,
    load_dts DATETIME2(3) NOT NULL DEFAULT SYSUTCDATETIME()
);
GO

CREATE TABLE dwh.dim_vehicle (
    vehicle_key INT IDENTITY(1,1) PRIMARY KEY,
    vin NVARCHAR(64) NOT NULL,
    [year] INT NULL,
    make NVARCHAR(100) NULL,
    model NVARCHAR(100) NULL,
    trim NVARCHAR(100) NULL,
    body NVARCHAR(100) NULL,
    transmission NVARCHAR(100) NULL,
    color NVARCHAR(50) NULL,
    interior NVARCHAR(50) NULL,
    is_current BIT NOT NULL DEFAULT 1,
    effective_from DATETIME2(3) NOT NULL DEFAULT SYSUTCDATETIME(),
    effective_to DATETIME2(3) NULL,
    CONSTRAINT UQ_dim_vehicle_vin UNIQUE (vin)
);
GO

CREATE TABLE dwh.dim_seller (
    seller_key INT IDENTITY(1,1) PRIMARY KEY,
    seller_name NVARCHAR(200) NOT NULL,
    CONSTRAINT UQ_dim_seller_name UNIQUE (seller_name)
);
GO

CREATE TABLE dwh.dim_location (
    location_key INT IDENTITY(1,1) PRIMARY KEY,
    state_code NVARCHAR(10) NOT NULL,
    CONSTRAINT UQ_dim_location_state UNIQUE (state_code)
);
GO

CREATE TABLE dwh.dim_date (
    date_key INT PRIMARY KEY,
    calendar_date DATE NOT NULL UNIQUE,
    [year] INT NOT NULL,
    [month] INT NOT NULL,
    [day] INT NOT NULL,
    [quarter] INT NOT NULL,
    month_name NVARCHAR(20) NOT NULL
);
GO

CREATE TABLE dwh.fact_car_sales (
    fact_id BIGINT IDENTITY(1,1) PRIMARY KEY,
    run_id BIGINT NOT NULL,
    sale_date_key INT NOT NULL,
    vehicle_key INT NOT NULL,
    seller_key INT NOT NULL,
    location_key INT NOT NULL,
    vehicle_condition DECIMAL(10,2) NULL,
    odometer INT NULL,
    mmr DECIMAL(18,2) NULL,
    selling_price DECIMAL(18,2) NULL,
    price_variance DECIMAL(18,2) NULL,
    load_dts DATETIME2(3) NOT NULL DEFAULT SYSUTCDATETIME(),
    CONSTRAINT FK_fact_car_sales_date FOREIGN KEY (sale_date_key) REFERENCES dwh.dim_date(date_key),
    CONSTRAINT FK_fact_car_sales_vehicle FOREIGN KEY (vehicle_key) REFERENCES dwh.dim_vehicle(vehicle_key),
    CONSTRAINT FK_fact_car_sales_seller FOREIGN KEY (seller_key) REFERENCES dwh.dim_seller(seller_key),
    CONSTRAINT FK_fact_car_sales_location FOREIGN KEY (location_key) REFERENCES dwh.dim_location(location_key),
    CONSTRAINT FK_fact_car_sales_run FOREIGN KEY (run_id) REFERENCES ctl.etl_run_log(run_id)
);
GO