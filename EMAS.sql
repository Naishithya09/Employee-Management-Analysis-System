--- Employee Management & Analytics System ---
--- CREATE DATABASE ---
use emploeemngmnt;

--- CREATE TABLES ---
create table Departments(
Dept_id int primary key,
Dept_name varchar(50) not null
);
create table Employees(
Emp_id int primary key,
Name varchar(100) not null,
DOB date not null,
Dept_id int,
Salary decimal(10,2) check(Salary>0),
Country varchar(100) default'India',
foreign key(Dept_id) references Departments(Dept_id)
);
create table Projects(
project_id int primary key,
project_name varchar(100) not null,
Budget decimal(12,2)
);
create table Employee_projects(
Emp_id int,
project_id int,
primary key(Emp_id,project_id),
foreign key(Emp_id) references Employees(Emp_id),
foreign key(project_id) references Projects(project_id)
);
show tables;

--- INSERT SAMPLE DATA ---
insert into Departments values (101,'HR'),(102,'IT'),(103,'Finance'),(104,'Marketing');
select * from Departments;
insert into Employees(Emp_id,Name,DOB,Dept_id,Salary,Country) values (1,'Rahul','1998-02-15',101,45000,'India'),(2,'Priya','1999-06-20',102,60000,'India'),(3,'Kiran','1997-11-10',103,55000,'USA'),(4,'Sneha','1998-04-08',102,80000,default),(5,'Arjun','1996-09-12',101,50000,default),(6,'Megha','1999-01-25',104,70000,'India');
select * from Employees;
insert into Projects values (201,'Payroll System',500000),(202,'HR Portal',300000),(203,'Inventory Management',700000),(204,'CRM System',600000);
select * from Projects;
insert into Employee_projects values (1,201),(2,202),(3,203),(4,204),(5,201),(6,202);
select * from Employee_projects;
desc Departments;

--- USER MANAGEMENT ---
--- Create HR user ---
create user 'hr_user'@'localhost' identified by 'hr123';

--- Grant read-only Access ---
grant select on emploeemngmnt.Employees to 'hr_user'@'localhost';
flush privileges;
show grants for 'hr_user'@'localhost';
grant update on emploeemngmnt.Employees to 'hr_user'@'localhost';
revoke update on emploeemngmnt.Employees from 'hr_user'@'localhost';
flush privileges;
show grants for 'hr_user'@'localhost';

--- ADVANCED ANALYTICS ---
--- Salary Rankings ---
select Emp_id,Name,Salary,Dept_id from Employees e where Salary>(
select avg(Salary) from Employees where Dept_id=e.Dept_id
);
select Emp_id,Name,Dept_id,Salary from Employees e where Salary=(
select max(Salary) from Employees where Dept_id=e.Dept_id
);
select Emp_id,Name,Salary,Dept_id, RANK() over(order by Salary desc) as SalaryRanks from Employees;

--- Department Average Salary ---
select Emp_id,Name,Dept_id,Salary, avg(Salary) over(partition by Dept_id) as Dept_AVG from Employees;

--- Running Total ---
select Emp_id,Name,Salary, sum(Salary) over(order by Emp_id) as Running_Total from Employees;

--- TRIGGER ---
--- log salary updates ---
create table salary_audit(
audit_id int auto_increment primary key,
Emp_id int,
oldSalary decimal(10,2),
newSalary decimal(10,2),
updatedOn timestamp default current_timestamp
);
delimiter $$
create trigger salaryupdatetrigger
after update on Employees
for each row
begin
if OLD.Salary <> NEW.Salary then insert into salary_audit(Emp_id,oldSalary,newSalary) values (OLD.Emp_id,OLD.Salary,NEW.Salary);
end if;
end$$
delimiter ;
update Employees set Salary=65000 where Emp_id=2;
select * from salary_audit;

--- VIEW ---
--- employee summary view ---
create view Employee_Summary as select e.Emp_id, e.Name, d.Dept_name as Department, e.Salary,e.Country from Employees e join Departments d on e.Dept_id=d.Dept_id;
select * from Employee_Summary;

--- STORED PROCEDURE ---
--- get employees by departments ---
delimiter $$
create procedure GetEmployeesByDepartment(IN p_dept_id int)
begin
select * from Employees where Dept_id=p_dept_id;
end $$
delimiter ;
call GetEmployeesByDepartment(102);
