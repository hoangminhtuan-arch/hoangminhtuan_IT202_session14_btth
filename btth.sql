create database btth_ss14;
use btth_ss14;

create table patient(
	patient_id int primary key,
    name varchar(255)
);

create table wallet(
	wallet_id int primary key,
    patient_id int,
    balance decimal(10,4),
    status varchar(50) check(status in("inactive","active")),
    foreign key (patient_id) references patient(patient_id)
);

create table products(
	product_id int primary key,
    name varchar(255),
    price decimal(10,4)
);

create table warehouse(
	warehouse_id int primary key,
    product_id int,
    quantity int,
    foreign key (product_id) references products(product_id)
);

insert into patient(patient_id, name)
values
(1, 'nguyen van a'),
(2, 'tran thi b'),
(3, 'le van c'),
(4, 'pham thi d');

insert into wallet(wallet_id, patient_id, balance,status)
values
(1, 1, 5000.0000,'inactive'),
(2, 2, 1200.0000,'active'),
(3, 3, 300.0000,'inactive'),
(4, 4, 10000.0000,'active');

insert into products(product_id, name, price)
values
(1, 'bandage', 50.0000),
(2, 'wheelchair', 2500.0000),
(3, 'crutch', 300.0000),
(4, 'oxygen tank', 1200.0000);

insert into warehouse(warehouse_id, product_id, quantity)
values
(1, 1, 100),
(2, 2, 5),
(3, 3, 20),
(4, 4, 2);

set autocommit = 0;

delimiter //
create procedure processequipmentpurchase(in patient_id_in int, in product_id_in int, in quantity_in int)
begin
	declare ismissingdata boolean;
    
    set ismissingdata = ismissingdata or(patient_id_in not in (
		select patient_id from patient
    ));
    
    set ismissingdata = ismissingdata or(product_id_in not in (
		select product_id_in from products
    ));
    
    if ismissingdata then
		signal sqlstate '45000'
        set message_text = "phải đủ dữ liệu";
    end if;
    
    start transaction;
    
    update warehouse
    set quantity = quantity - quantity_in
    where product_id = patient_id_in;
    
    update wallet
    set balance = balance - (select price from products where product_id_in = product_id)
    where patient_id = patient_id_in;
    
    if (select balance from wallet where patient_id = patient_id_in) < 0 then
		select "thất bại: số dư ví không đủ";
		rollback;
    end if;
    
    if (select quantity from warehouse where product_id = patient_id_in) < 0 then
		select "thất bại: kho không đủ sản phẩm";
		rollback;
    end if;
    
    if (select status from wallet where patient_id = patient_id_in) = "inactive" then
		select "thất bại: ví đang bị khóa";
		rollback;
    end if;
    
    commit;
    
end //
delimiter ;


-- mua hàng hợp lệ
call processequipmentpurchase(4, 1, 2);

-- hết hàng 
call processequipmentpurchase(4, 4, 10);

-- không đủ tiền 
call processequipmentpurchase(2, 2, 1);

-- tai khoan bi khoa
call processequipmentpurchase(1, 1, 1);
