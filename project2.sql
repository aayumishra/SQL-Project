use project;

#1. Problem Statement:- Doctor Performance & Salary
#Find the top 3 doctors who have treated the highest number of patients, 
#but only include doctors whose salary is above the average salary of all doctors.
# Show doctor’s name, department, patient count, and their rank by salary.

select d.doctor_id ,
	   concat(d.first_name,' ',d.last_name) as doctor_name,
       dep.name ,
       count(t.patient_id) as patient_count,
       rank() over (order by d.salary desc) as salary_rank
from Doctors d
join Treatments t 
	on d.doctor_id = t.doctor_id
join Departments dep
	on d.department_id = dep.department_id
where d.salary > (select avg(salary) from Doctors)
Group by d.doctor_id , d.first_name , d.last_name , dep.name , d.salary
order by patient_count Desc
limit 3;


#2. Problem Statement:- Patient Billing Analysis
#List all patients whose total billing amount is greater than the average billing amount across all patients. 
#Display patient’s name, city, total bill, and their cumulative bill sum across the hospital / add 500 perday hospital charges in bill .


 -- select concat(p.first_name,' ',p.last_name) as Patient_name,
--  case 
-- 			when p.discharge_date is NULL then 'currently admitted'
-- 			else ((datediff(p.discharge_date , p.admission_date)* 500)+ b.total_amount)- b.discount
--       end as total_hospital_tretment_WithDiscount_bill 
--  from Patients as p 
--  join Billing as b
--  	on p.patient_id = b.patient_id ;
    
    
    
    

WITH PatientBills AS (select concat(p.first_name,' ',p.last_name) as Patient_name,
	   p.city,
       t.cost as treatment_bill,
       
       #Calculate total bill including stay charges
      case 
			when p.discharge_date is NULL then 'currently admitted'
			else ((datediff(p.discharge_date , p.admission_date)* 500)+ b.total_amount)- b.discount
      end as total_hospital_tretment_WithDiscount_bill 
from Patients as p 
join Treatments as t
	on p.patient_id = t.patient_id 
join Billing as b
	on t.treatment_id = b.treatment_id
)
select Patient_name,
	   city,
       treatment_bill,
       total_hospital_tretment_WithDiscount_bill
from PatientBills
where total_hospital_tretment_WithDiscount_bill > (select avg(total_hospital_tretment_WithDiscount_bill) from PatientBills)
order by total_hospital_tretment_WithDiscount_bill DESC;


#3. Problem Statement :- Frequent Patients
#Identify patients who had more than 1 appointment. 
#Show patient name, number of appointments, and rank them in descending order of visits.
select concat(p.first_name,' ',p.last_name) as patient_name,
	   count(a.appointment_id) as total_appointment,
       rank() over(order by count(a.appointment_id) DESC) as visits_rank
From Patients p
join Appointments a
	on p.patient_id = a.patient_id
group by p.patient_id , p.first_name , p.last_name ,p.patient_id
having count(a.appointment_id) > 1;



#4. Problem Statement:- Highest Paid Doctor per Department
#Find the highest-paid doctor in each department. Display doctor’s full name, specialization, department, and salary.
select concat(d.first_name,' ',d.last_name) as doctors_name,
	   d.specialization,
       dep.name AS department,
       d.salary
from Doctors d
join Departments dep
	on d.department_id = dep.department_id
group by d.doctor_id , d.first_name , d.last_name , d.specialization ,dep.name, d.salary , d.department_id
having d.salary = (
			select max(salary)
            from doctors
            where department_id = d.department_id
);

#5. Problem statement:- Doctor Workload
#Find the number of treatments handled by each doctor and compare it with the hospital average. 
#Show doctor name, specialization, treatment_count, and whether workload is "Above Avg" or "Below Avg".

select d.doctor_id , 
	   concat(d.first_name,' ',d.last_name) as doctors_name,
       d.specialization,
       count(t.doctor_id) as treatment_count,
       case 
			when count(t.doctor_id) > (select AVG(treatment_count) 
									   from(select count(t2.doctor_id) as treatment_count
                                       from Treatments t2
                                       Group by doctor_id)
                                       as avg_count) then 'Above Avg'
			Else 'Below Avg'
		end AS workload 
from Doctors d
join Treatments t 
	on d.doctor_id = t.doctor_id
group by d.doctor_id , d.first_name, d.last_name, d.specialization;


#6. Problem Statement:- Appointment Diagnosis Trend
#List the top 5 most common diagnoses with their count of appointments.
select d.doctor_id , 
	   concat(d.first_name,' ',d.last_name) as doctors_name , 
       count(a.doctor_id) as count_appointment ,
       a.diagnosis
       
from Doctors d
join Appointments a 
	on d.doctor_id = a.doctor_id
group by d.doctor_id , d.first_name, d.last_name , a.diagnosis
order by count_appointment Desc
limit 5;


#7. Problem Statement:- Department-wise Revenue
#Show each department’s total revenue (billing after discount), 
#number of patients treated, and average revenue per patient./ including hospital charges

select dep.name as Department_name ,
	   count(distinct p.patient_id) as patient_treated,
       
       #department’s total revenue
      sum( case 
			#if discharge date is null it means The patient is still admitted then calculate the total bill plus hospital charges basis of curdate
			when p.discharge_date is Null then(b.total_amount - b.discount)+ 
            datediff(curdate(),p.admission_date)* 500
            
            #else , calculate the total bill plus hospital charges basis of discharge date , admission date
            Else (b.total_amount - b.discount)+ 
            datediff(p.discharge_date,p.admission_date)* 500
		END) as Department_Wise_Total_Revenue,
        
       #average revenue per patient :- use round instead of avg because (up to 2 decimal places only.)
      Round( sum( case 
			when p.discharge_date is Null then(b.total_amount - b.discount)+ 
            datediff(curdate(),p.admission_date)* 500
            
            Else (b.total_amount - b.discount)+ 
            datediff(p.discharge_date,p.admission_date)* 500
		        END)/ count(distinct p.patient_id), 2) as avg_revenue_per_patient
       
from Departments dep
join Patients p 
	on dep.department_id = p.department_id
join Billing b
	on p.patient_id = b.patient_id
group by dep.name ;

#8. Problem Statement:- Pending Patients
#List all patients who are still admitted (no discharge date). 
#Display patient’s name, city, admission days till today, and responsible doctor from appointments if any.

select concat(p.first_name,' ',p.last_name) as patient_name,
	   p.city ,
       datediff(curdate(),p.admission_date) as admission_days,
       concat(d.first_name,' ',d.last_name) as responsible_doctor
from Appointments a
left join patients p 
	on p.patient_id = a.patient_id
left join Doctors d
	on a.doctor_id = d.doctor_id
where p.discharge_date is null;









