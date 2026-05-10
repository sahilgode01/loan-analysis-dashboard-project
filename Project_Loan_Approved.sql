create database Loan_Data;
alter table loan_approved drop column Sr_No;
select * from loan_approved;
alter table loan_approved add total_income int;
update loan_approved set total_income = ApplicantIncome + CoapplicantIncome;

-- SECTION 1 Basic SQL Queries
-- View the first 10 records from the table
select * from loan_approved limit 10;

-- Count the total number of loan applications
select count(loan_ID) from loan_approved;

-- List all unique property areas
select distinct(property_area) from loan_approved;

-- Show all applicants who are self-employed and have an income above 5000
select * from loan_approved where Self_Employed = "Yes" and ApplicantIncome > 5000;

-- Find the total number of approved loans
select count(*) as loan_approved from loan_approved where loan_status = 'Y'; 


-- SECTION 2 Aggregation & Grouping
-- Find average loan amount by education level
select education, round(avg(LoanAmount), 2) as avg_loan_amount from loan_approved group by education;

-- Find average total income (Applicant + Coapplicant) by marital status
select married, round(avg(applicantincome + CoapplicantIncome), 2) as avg_total_income 
from loan_approved group by married;

-- Show average loan amount by credit history
select Credit_History, round(avg(loanamount), 2) from loan_approved group by Credit_History;

-- Find total applications and approval rate by gender
SELECT 
    Gender,
    COUNT(*) AS total_applications,
    SUM(CASE WHEN Loan_Status = 'Y' THEN 1 ELSE 0 END) AS approved_loans,
    round((SUM(CASE WHEN Loan_Status = 'Y' THEN 1 ELSE 0 END)/ count(*) * 100.0), 2) AS approval_rate
FROM loan_approved
GROUP BY Gender;

-- Show approval rate by property area
select Property_Area, sum(case when loan_status = 'Y' then 1 else 0 end) * 100.0 / count(*) 
as approval_rate from loan_approved group by Property_Area;


-- SECTION 3 Filtering & Conditions
-- Show applicants who are graduates, not self-employed, and have loan amount greater than 150
select * from loan_approved where education = 'Graduate' and Self_Employed = 'No' and loanamount >= 150;

-- Display approved loans from urban area with good credit history
select * from loan_approved where property_area = 'Urban' and Credit_History = 1 and Loan_Status = 'Y';

-- List top 5 applicants with highest total income
select *, (ApplicantIncome + CoapplicantIncome) as total_income from loan_approved order by total_income desc limit 5; 


-- SECTION 4 — Derived Columns & CASE WHEN
-- Create derived columns for total income for each applicant.
select *, (ApplicantIncome + CoapplicantIncome) as total_income from loan_approved;

-- Classify applicants into income groups (Low, Medium, High) based on applicant income..
select  Loan_ID, applicantincome + coapplicantincome as Total_Income ,
	case
		when applicantincome + coapplicantincome <= 3000 then "Low Income"
        when applicantincome + coapplicantincome between 3000 and 7000 then "Medium Income"
        else "High Income"
	end as Income_Group
from loan_approved;

-- Find average loan amount for each income group.
select 
	case
		when applicantincome + coapplicantincome <= 3000 then "Low Income"
        when applicantincome + coapplicantincome between 3000 and 7000 then "Medium Income"
        else "High Income"
	end as Income_Group,
    round(avg(LoanAmount), 2) as avg_loan_amount
from loan_approved group by income_group;


-- SECTION 5 Subqueries & Nested Analysis
-- Find the applicants whose loan amount is greater than the overall average loan amount
select round(avg(loanamount), 2) from loan_approved;
select * from loan_approved where loanamount > (select round(avg(loanamount),2) from loan_approved);

-- Identify the property area with the highest average total income
select Property_Area, round(avg(applicantincome + coapplicantincome), 2) 
as total_income from loan_approved 
group by Property_Area order by total_income desc limit 1;

-- List all applicants whose income is above the average income of their education category
select avg(total_income) from loan_approved;

select * from loan_approved where total_income > 
(select avg(applicantincome + coapplicantincome) as total_income from loan_approved) order by education;


-- SECTION 6 Window Functions
-- Rank applicants based on total income (highest income rank = 1)
select *, rank() over(order by total_income desc) as rn from loan_approved;

-- Show average loan amount per property area using a window function
select distinct property_area, avg(loanamount) over(partition by Property_Area) as avg_loan_amount 
from loan_approved;

-- Calculate approval rate by education using grouping or window function
select education, round(sum(case when loan_status = 'Y' then 1 else 0 end)* 100.0 / count(*),2)
as approval_rate from loan_approved group by education;


-- SECTION 7 Business Insights & Combined Analysis
-- Compare approval rate by credit history and education level to find which combination performs best
select credit_history, education, count(*) as total_applications, 
sum(case when loan_status = 'Y' then 1 else 0 end) as approved_loans, 
round(sum(case when loan_status = 'Y' then 1 else 0 end)* 100.0 /count(*),2) as approval_rate 
from loan_approved group by Credit_History, education order by approval_rate desc;

-- Find the combination of property area and education with highest approval rate
select property_area, education, count(*) as total_applications,
sum(case when loan_status = 'Y' then 1 else 0 end) as approvals,
round(sum(case when loan_status = 'Y' then 1 else 0 end)* 100.0 / count(*), 2) as approval_rate
from loan_approved group by Property_Area, education order by approval_rate desc;

-- Compare approval rate for self-employed vs non self-employed applicants by credit history
select Self_Employed, Credit_History, count(*) as total_applications,
sum(case when loan_status = 'Y' then 1 else 0 end) as approvals,
round(sum(case when loan_status = 'Y' then 1 else 0 end)* 100.0 / count(*), 2) as approval_rate
from loan_approved group by Self_Employed, Credit_History order by approval_rate desc;











