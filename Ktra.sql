-- Tạo DATA BASE
CREATE DATABASE ktra_Day1;
USE ktra_Day1;

-- Tạo bảng
CREATE TABLE Pasengers(
	passenger_id VARCHAR(5) PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    phone VARCHAR(15) UNIQUE,
    card_type VARCHAR(50),
    balance DECIMAL(10,2) CHECK ( balance >= 0),
    join_date DATE
);

CREATE TABLE Routes(
	route_id VARCHAR(5) PRIMARY KEY,
    route_name VARCHAR(100) NOT NULL,
    start_point VARCHAR(100),
    end_point VARCHAR(100),
    distance DECIMAL(5,2) CHECK(distance > 0),
    base_fare DECIMAL(10,2) CHECK (base_fare > 0)
);

CREATE TABLE Buses(
	bus_id VARCHAR(5) PRIMARY KEY,
    plate_number VARCHAR(15) UNIQUE,
    route_id VARCHAR(5),
    capacity INT NOT NULL,
    battery_level INT NOT NULL,
    FOREIGN KEY (route_id) references Routes(route_id)
);

CREATE TABLE Tickets(
	ticket_id INT PRIMARY KEY AUTO_INCREMENT,
    passenger_id VARCHAR(5),
    bus_id VARCHAR(5),
    tap_time DATETIME,
    status VARCHAR(20) CHECK( status IN ('SUCCESS','FAILED','PENDING')),
    FOREIGN KEY (bus_id) REFERENCES Buses(bus_id),
    FOREIGN KEY (passenger_id) REFERENCES Pasengers(passenger_id)
);

-- Thêm rằng buôc UNIQUE Cho cặp (passenger_id và bus_id)
ALTER TABLE TIckets
ADD CONSTRAINT unique_passenger_bus UNIQUE (passenger_id,bus_id);

-- Chèn dữ liệu 
INSERT INTO Pasengers
VALUES
('P01','Nguyễn Văn Hùng','0911222333','Student','50000','2025-01-01'),
('P02','Lê Thị Mai','0988777555','Elder','100000','2025-02-10'),
('P03','Trần Hoàng Long','0905444333','Normal','20000','2025-03-05'),
('P04','Phạm Thu Thảo','0977111222','Student','30000','2025-04-15');

INSERT INTO Routes
VALUES
('R01','Tuyến E01','Bến xe Mỹ Đình','Công viên Thống Nhất','15.50','7000'),
('R02','Tuyến E02','Hào Nam','Khu đô thị Ocean Park','22.00','9000'),
('R03','Tuyến E03','Sân bay Nội Bài','Cầu giấy','30.00','15000');

INSERT INTO Buses
VALUES
('B01','29E-001.01','R01','45','85'),
('B02','29E-002.15','R02','50','40'),
('B03','29E-003.09','R01','45','15');

INSERT INTO Tickets
VALUES
(1, 'P01', 'B01' ,'2025-11-10 07:15:00', 'Success'),
(2, 'P02', 'B02' ,'2025-11-10 08:30:00', 'Success'),
(3, 'P03', 'B01' ,'2025-11-11 17:45:00', 'Failed'),
(4, 'P04', 'B03' ,'2025-11-12 06:00:00', 'Success');

UPDATE Routes
SET base_fare = base_fare*1.1
WHERE(route_id = 'R02');

UPDATE Pasengers
SET card_type = 'Premium'
WHERE (passenger_id = 'P03');

DELETE 
FROM Tickets
WHERE ( status = 'Failed');

ALTER TABLE Buses
ADD CONSTRAINT valid_battery_level CHECK (battery_level BETWEEN 0 AND 100);

ALTER TABLE Tickets
ALTER COLUMN status SET DEFAULT 'Success';

ALTER TABLE Pasengers
ADD COLUMN Gender VARCHAR(10);
-- Phần 2
-- 10
SELECT (route_name)
FROM Routes
WHERE (distance > 20);
-- 11
SELECT full_name, phone
FROM Pasengers
WHERE card_type = 'Student';
-- 12
SELECT bus_id, plate_number, battery_level
FROM Buses
ORDER BY battery_level DESC;
-- 13
SELECT *
FROM Tickets
ORDER BY tap_time ASC;
-- 14
SELECT route_name, base_fare
FROM Routes
ORDER BY route_id
LIMIT 2
OFFSET 1;
-- 15
SET SQL_SAFE_UPDATES = 0;
UPDATE Routes r
JOIN Buses b
ON r.route_id = b.route_id
SET r.base_fare = r.base_fare * 0.5
WHERE r.start_point = 'Hạo Nam';
-- 16
UPDATE Routes
SET start_point = UPPER(start_point),
	end_point = UPPER(end_point);
-- 17
DELETE 
FROM Buses
WHERE battery_level= 0;

-- Truy vấn nâng cao
-- 18
SELECT s.ticket_id, p.full_name, b.plate_numberm, r.router_name
FROM Tickets s
JOIN Pasengers p
	ON ( s.passenger_id = p.passenger_id)
JOIN Buses b
	ON ( s.bus_id = b.bus_id)
JOIN Routers r
	ON ( s.router_id = r.router_id)
WHERE s.status = 'Success';
-- 19
SELECT 
	r.route_id,
	r. route_name,
    COUNT(b.bus_id) AS total_bus
FROM ROutes r
LEFT JOIN Buses b ON r.route_id = b.route_id
GROUP BY r.route_id, r.route_name;
-- 20
SELECT 
    p.passenger_id,
    p.full_name,
    SUM(r.base_fare) AS total_spent
FROM Tickets t
JOIN Pasengers p ON t.passenger_id = p.passenger_id
JOIN Buses b ON t.bus_id = b.bus_id
JOIN Routes r ON b.route_id = r.route_id
WHERE t.status = 'Success'
GROUP BY p.passenger_id, p.full_name;
-- 23
SELECT DISTINCT
    p.full_name
FROM Tickets t
JOIN Pasengers p ON t.passenger_id = p.passenger_id
JOIN Buses b ON t.bus_id = b.bus_id
WHERE b.plate_number = '29E-001.01'
  AND t.status = 'Success';
-- 24
SELECT 
    b.bus_id,
    b.plate_number,
    b.battery_level,
    r.route_name
FROM Buses b
JOIN Routes r ON b.route_id = r.route_id
WHERE b.battery_level < 20;
-- 25
SELECT 
    r.route_id,
    r.route_name,
    COUNT(t.ticket_id) AS total_tap
FROM Tickets t
JOIN Buses b ON t.bus_id = b.bus_id
JOIN Routes r ON b.route_id = r.route_id
GROUP BY r.route_id, r.route_name
ORDER BY total_tap DESC
LIMIT 1;	