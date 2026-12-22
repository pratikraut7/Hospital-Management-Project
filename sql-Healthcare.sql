
-- 1. Appointments table
CREATE TABLE appointments (
    appointment_id VARCHAR(10) PRIMARY KEY,
    patient_id VARCHAR(10),
    doctor_id VARCHAR(10),
    appointment_date DATE,
    appointment_time TIME,
    reason_for_visit VARCHAR(100),
    status VARCHAR(30)
);


-- 2. Treatments table
CREATE TABLE treatments (
    treatment_id VARCHAR(10) PRIMARY KEY,
    appointment_id VARCHAR(10) REFERENCES appointments(appointment_id),
    treatment_type VARCHAR(100),
    description VARCHAR(150),
    cost NUMERIC(12,2),
    treatment_date DATE
);


-- 3. Billing table
CREATE TABLE billing (
    bill_id VARCHAR(10) PRIMARY KEY,
    patient_id VARCHAR(10),
    treatment_id VARCHAR(10) REFERENCES treatments(treatment_id),
    bill_date DATE,
    amount NUMERIC(12,2),
    payment_method VARCHAR(50),
    payment_status VARCHAR(30)
);

select * from appointments;
select * from billing;
select * from treatments;



-- count Appointment by status
select status,count(appointment_id) as appoinment
from appointments
group by status;




-- find the average and highest treatment cost by type

select t.treatment_type,
avg(b.amount) as avg_treatment_cost,
max(b.amount) as highest_treatment_cost
from treatments t 
join billing b
on t.treatment_id=b.treatment_id
group by t.treatment_type;


-- summarize billing by payment status and method
select payment_method ,payment_status, count(*) 
from billing
group by payment_status,payment_method;


-- View Appintment alongside their treatment

select a.appointment_id,a.patient_id,a.status,
t.treatment_id,t.treatment_type
from appointments a
inner join
treatments t 
on a.appointment_id=t.appointment_id;


-- total treatment cost per doctor

select a.doctor_id,count(t.treatment_id),sum(t.cost),t.treatment_type
from appointments a 
join treatments t 
on a.appointment_id=t.appointment_id
group by a.doctor_id,t.treatment_type;


-- which patietent have completed visits with paid bills ,
--what treatment treatment they had and how much they paid in total



select a.patient_id,a.status,t.treatment_type,
sum(b.amount) as total_amt ,b.payment_status
from appointments a 
inner join
treatments t 
on a.appointment_id=t.appointment_id
inner join billing b 
on a.patient_id=b.patient_id
where a.status='Completed' and b.payment_Status='Paid'
group by a.patient_id ,a.status,b.payment_status, t.treatment_type;


--which treatment types generate a total cost above 
-- the avg total cost across all treatment types

select treatment_type,
sum(cost) as total_cost
from treatments

group by treatment_type
having sum(cost)>(
select avg(type_total) from ( 

select sum(cost) as type_total
from treatments
group by treatment_type

) category);


-- which payment methods have 
--atleast 60 bills , and what are their,
-- average and maximum bill amount 


select payment_method,count(bill_id),round(avg(amount),2),max(amount)
from billing 
group by payment_method
having count(bill_id)>=60;
