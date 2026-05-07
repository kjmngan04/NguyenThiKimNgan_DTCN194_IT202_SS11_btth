create database btth_ss11;
use btth_ss11;

-- Bảng thuốc
create table Medicines (
medicine_id int primary key,
name varchar(100) not null,
price decimal(18,2) not null,
stock int not null default 0
);

-- Bảng công nợ bệnh nhân
create table Patient_Invoices (
patient_id int primary key,
total_due decimal(18,2) not null default 0,
last_updated datetime default current_timestamp
);
-- Thuốc
insert into Medicines values
(1, 'Amoxicillin 500mg', 15000, 100),
(2, 'Panadol Extra', 5000, 5),
(3, 'Vitamin C', 8000, 50);

-- Công nợ bệnh nhân
insert into Patient_Invoices values
(1, 0, NOW()),
(2, 100000, NOW()),
(3, 50000, NOW());

delimiter //

create procedure ProcessPrescription(in p_patient_id int, in p_medicine_id int,in p_quantity int,
in p_discount_code varchar(50),
out p_message varchar(255)
)
begin
declare v_price decimal(18,2);
declare v_stock int;
declare v_total decimal(18,2);
    
if p_quantity <= 0 then
set p_message = 'Thất bại: Số lượng không hợp lệ';
else
select price, stock
into v_price, v_stock
from Medicines
where medicine_id = p_medicine_id;

-- Kiểm tra thuốc tồn tại
if v_price is null then
set p_message = 'Thất bại: Thuốc không tồn tại';
-- Kiểm tra tồn kho
elseif v_stock < p_quantity then
set p_message = 'Thất bại: Kho không đủ thuốc';
else
update Medicines
set stock = stock - p_quantity
where medicine_id = p_medicine_id;
set v_total = p_quantity * v_price;

if p_discount_code = 'NV-RIKKEI' then
set v_total = v_total * 0.5;
end if;

-- Cộng công nợ
update Patient_Invoices
set total_due = total_due + v_total,last_updated = NOW()
where patient_id = p_patient_id;
set p_message = 'Thành công: Đã xử lý đơn thuốc';
end if;
end if;
end//
delimiter ;

set @msg = '';

call ProcessPrescription(1,1,2,null,@msg);
select @msg;
-- Kiểm tra dữ liệu
select * from Medicines;
select * from Patient_Invoices;
-- Có mã giảm giá NV-RIKKEI
set @msg = '';
call ProcessPrescription(2,1,4,'NV-RIKKEI',@msg);

select @msg;

select * from Medicines;
select * from Patient_Invoices;

set @msg = '';

call ProcessPrescription(3,2,10,null,@msg);

select @msg;

select * from Medicines;
select * from Patient_Invoices;
