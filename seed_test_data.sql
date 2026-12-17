-- seed_test_data.sql: fictional sample records for testing the whole system.
-- Run AFTER schema_fixed.sql. Safe to run again: it empties the tables first and restarts the ids at 1.
-- All names, numbers and cases are made up. Dates are relative to today, so the dashboard and reports always show results.
--
-- What is inside: 3 prisons, 22 cells, 28 prisoners (24 in custody, 4 released), 14 staff, 31 admissions, 31 cases with hearings
-- and sentences, 33 visitors, 44 visits, 6 doctors, 30 medical records, 8 programs and 31 enrolments.
-- Names and relationships were checked: fathers, brothers and sons have male names; mothers, sisters and daughters have female names;
-- a spouse always has the opposite gender of the prisoner; cells hold prisoners of one gender only; Lakeside Women's Prison holds women only.

TRUNCATE prisoner_program, rehabilitation_program, medical_record, medical_staff,
         visit, visitor, sentence, court_hearing, case_crime, criminal_case, crime, court,
         cell_assignment, prisoner_admission, staff_assignment, staff, department,
         cell, prison, prisoner
RESTART IDENTITY CASCADE;


-- Prisons
INSERT INTO prison (prison_name, loc, prison_type, capacity, contact_no, established_date) VALUES
 ('Riverside Central Prison', 'Lahore', 'Central', 1200, '042-1110001', '1985-03-12'),  -- id 1
 ('Northgate District Jail', 'Sialkot', 'District', 400, '052-1110002', '1998-07-01'),  -- id 2
 ('Lakeside Women''s Prison', 'Lahore', 'Women''s', 300, '042-1110003', '2005-10-20');  -- id 3

-- Departments
INSERT INTO department (dept_name, description) VALUES
 ('Security', 'Guards, patrols and cell checks'),  -- id 1
 ('Administration', 'Records, admissions and releases'),  -- id 2
 ('Rehabilitation', 'Education, training and counselling'),  -- id 3
 ('Visitation', 'Visitor screening and supervision'),  -- id 4
 ('Medical Services', 'Health care and hygiene'),  -- id 5
 ('Legal Affairs', 'Court dates and legal paperwork');  -- id 6

-- Staff
INSERT INTO staff (prison_id, first_name, last_name, designation, cnic, gender, contact_no, joining_date, salary) VALUES
 (1, 'Tahir', 'Mahmood', 'Warden', '34101-1111111-1', 'MALE', '0311-1000001', '2015-04-01', 185000),  -- id 1
 (1, 'Saima', 'Anwar', 'Deputy Warden', '34101-2222222-2', 'FEMALE', '0311-1000002', '2018-09-15', 150000),  -- id 2
 (1, 'Adnan', 'Farooq', 'Guard', '34101-3333333-3', 'MALE', '0311-1000003', '2020-02-10', 65000),  -- id 3
 (1, 'Rubina', 'Kausar', 'Clerk', '34101-4444444-4', 'FEMALE', '0311-1000004', '2019-06-01', 72000),  -- id 4
 (2, 'Shahid', 'Latif', 'Warden', '34101-5555555-5', 'MALE', '0311-1000005', '2016-01-20', 170000),  -- id 5
 (2, 'Amna', 'Rauf', 'Counsellor', '34101-6666666-6', 'FEMALE', '0311-1000006', '2021-08-05', 95000),  -- id 6
 (1, 'Bashir', 'Ahmad', 'Guard', '34101-7000301-7', 'MALE', '0311-1000007', '2019-03-01', 64000),  -- id 7
 (3, 'Nasreen', 'Bibi', 'Matron', '34101-7000344-8', 'FEMALE', '0311-1000008', '2017-05-10', 78000),  -- id 8
 (2, 'Mudassar', 'Saeed', 'Guard', '34101-7000387-9', 'MALE', '0311-1000009', '2018-02-01', 63000),  -- id 9
 (3, 'Sobia', 'Naz', 'Counsellor', '34101-7000430-0', 'FEMALE', '0311-1000010', '2020-07-15', 92000),  -- id 10
 (2, 'Waqar', 'Hussain', 'Deputy Warden', '34101-7000473-1', 'MALE', '0311-1000011', '2019-11-01', 145000),  -- id 11
 (3, 'Hira', 'Javed', 'Clerk', '34101-7000516-2', 'FEMALE', '0311-1000012', '2021-03-01', 70000),  -- id 12
 (1, 'Irfan', 'Malik', 'Guard', '34101-7000559-3', 'MALE', '0311-1000013', '2022-06-01', 62000),  -- id 13
 (3, 'Kausar', 'Parveen', 'Warden', '34101-7000602-4', 'FEMALE', '0311-1000014', '2016-09-01', 175000);  -- id 14

-- Staff assignments (one active department per staff member)
INSERT INTO staff_assignment (staff_id, department_id, start_date, end_date, assign_status) VALUES
 (1, 2, '2015-04-01', NULL, 'Active'),
 (2, 1, '2018-09-15', '2022-01-01', 'Ended'),
 (2, 2, '2022-01-02', NULL, 'Active'),
 (3, 1, '2020-02-10', NULL, 'Active'),
 (4, 2, '2019-06-01', NULL, 'Active'),
 (5, 1, '2016-01-20', NULL, 'Active'),
 (6, 3, '2021-08-05', NULL, 'Active'),
 (7, 4, '2019-03-01', '2021-12-31', 'Ended'),
 (7, 1, '2022-01-01', NULL, 'Active'),
 (8, 1, '2017-05-10', NULL, 'Active'),
 (9, 1, '2018-02-01', NULL, 'Active'),
 (10, 3, '2020-07-15', NULL, 'Active'),
 (11, 2, '2019-11-01', NULL, 'Active'),
 (12, 6, '2021-03-01', NULL, 'Active'),
 (13, 1, '2022-06-01', NULL, 'Active'),
 (14, 2, '2016-09-01', NULL, 'Active');

-- Courts
INSERT INTO court (court_name, loc, contact_no) VALUES
 ('Sessions Court Lahore', 'Lahore', '042-9200001'),  -- id 1
 ('District Court Sialkot', 'Sialkot', '052-9200002'),  -- id 2
 ('High Court Bench', 'Lahore', '042-9200003'),  -- id 3
 ('Magistrate Court Lahore', 'Lahore', '042-9200004'),  -- id 4
 ('Sessions Court Multan', 'Multan', '061-9200005');  -- id 5

-- Crimes
INSERT INTO crime (crime_name, crime_category, description, legal_reference) VALUES
 ('Theft', 'Property', 'Taking property without consent', 'Sec. 379'),  -- id 1
 ('Robbery', 'Property', 'Theft with force or threat', 'Sec. 392'),  -- id 2
 ('Fraud', 'Financial', 'Deception for financial gain', 'Sec. 420'),  -- id 3
 ('Assault', 'Violence', 'Physical attack on a person', 'Sec. 337'),  -- id 4
 ('Cyber crime', 'Digital', 'Offences using computers or networks', 'PECA 2016'),  -- id 5
 ('Drug possession', 'Narcotics', 'Holding controlled substances', 'CNSA 1997'),  -- id 6
 ('Forgery', 'Financial', 'Making false documents', 'Sec. 465'),  -- id 7
 ('Burglary', 'Property', 'Entering a building to steal', 'Sec. 457'),  -- id 8
 ('Kidnapping', 'Violence', 'Taking a person against their will', 'Sec. 365'),  -- id 9
 ('Extortion', 'Financial', 'Obtaining money by threats', 'Sec. 384'),  -- id 10
 ('Money laundering', 'Financial', 'Hiding the source of illegal money', 'AMLA 2010'),  -- id 11
 ('Arson', 'Property', 'Deliberately setting fire', 'Sec. 435');  -- id 12

-- Prisoners
INSERT INTO prisoner (first_name, last_name, father_name, cnic, gender, dob, address, city, contact, reg_date) VALUES
 ('Imran', 'Siddiqui', 'Rashid Siddiqui', '35201-1111111-1', 'MALE', '1988-04-02', 'House 12, Gulberg', 'Lahore', '0300-1111111', CURRENT_DATE - 650  /* Imran Siddiqui */),  -- id 1
 ('Faisal', 'Mehmood', 'Mehmood Akhtar', '35201-2222222-2', 'MALE', '1992-09-18', 'Street 4, Model Town', 'Lahore', '0301-2222222', CURRENT_DATE - 500  /* Faisal Mehmood */),  -- id 2
 ('Zainab', 'Qureshi', 'Tariq Qureshi', '35201-3333333-3', 'FEMALE', '1990-12-05', 'Flat 3, Johar Town', 'Lahore', '0302-3333333', CURRENT_DATE - 330  /* Zainab Qureshi */),  -- id 3
 ('Hassan', 'Raza', 'Raza Hussain', '35201-4444444-4', 'MALE', '1985-07-30', 'Mohalla Qila', 'Sialkot', NULL, CURRENT_DATE - 700  /* Hassan Raza */),  -- id 4
 ('Bilal', 'Ahmed', 'Ahmed Khan', '35201-5555555-5', 'MALE', '1995-01-22', 'Village Dhodha', 'Sialkot', '0303-5555555', CURRENT_DATE - 260  /* Bilal Ahmed */),  -- id 5
 ('Kamran', 'Yousaf', 'Yousaf Ali', '35201-6666666-6', 'MALE', '1979-05-14', 'Block C, Samanabad', 'Lahore', '0304-6666666', CURRENT_DATE - 900  /* Kamran Yousaf */),  -- id 6
 ('Nadia', 'Shaikh', 'Iqbal Shaikh', '35201-7777777-7', 'FEMALE', '1993-03-27', 'Street 9, Wapda Town', 'Lahore', '0305-7777777', CURRENT_DATE - 210  /* Nadia Shaikh */),  -- id 7
 ('Usman', 'Ghani', 'Ghani Ullah', '35201-8888888-8', 'MALE', '1987-11-11', 'Sector D, Satellite Town', 'Sialkot', '0306-8888888', CURRENT_DATE - 1200  /* Usman Ghani */),  -- id 8
 ('Tariq', 'Butt', 'Nazir Butt', '35201-4000333-9', 'MALE', '1984-02-11', 'House 45, Ichra', 'Lahore', '0310-2000009', CURRENT_DATE - 400  /* Tariq Butt */),  -- id 9
 ('Sajid', 'Chaudhry', 'Ghulam Chaudhry', '35201-4000370-0', 'MALE', '1990-06-23', 'Street 7, Samanabad', 'Lahore', '0310-2000010', CURRENT_DATE - 380  /* Sajid Chaudhry */),  -- id 10
 ('Naveed', 'Awan', 'Aslam Awan', '35201-4000407-1', 'MALE', '1982-10-05', 'Block B, Faisal Town', 'Lahore', NULL, CURRENT_DATE - 300  /* Naveed Awan */),  -- id 11
 ('Rizwan', 'Malik', 'Abdul Malik', '35201-4000444-2', 'MALE', '1996-03-30', 'Mohalla Islampura', 'Lahore', '0310-2000012', CURRENT_DATE - 1100  /* Rizwan Malik */),  -- id 12
 ('Zubair', 'Khan', 'Noman Khan', '35201-4000481-3', 'MALE', '1993-12-14', 'House 8, Shalimar', 'Lahore', '0310-2000013', CURRENT_DATE - 120  /* Zubair Khan */),  -- id 13
 ('Adeel', 'Mirza', 'Shafiq Mirza', '35201-4000518-4', 'MALE', '1989-08-27', 'Street 3, Mughalpura', 'Lahore', NULL, CURRENT_DATE - 90  /* Adeel Mirza */),  -- id 14
 ('Shoaib', 'Rana', 'Munir Rana', '35201-4000555-5', 'MALE', '1986-05-09', 'Village Kot Lakhpat', 'Lahore', '0310-2000015', CURRENT_DATE - 800  /* Shoaib Rana */),  -- id 15
 ('Waseem', 'Gill', 'Anwar Gill', '35201-4000592-6', 'MALE', '1991-01-17', 'Street 11, Baghbanpura', 'Lahore', '0310-2000016', CURRENT_DATE - 60  /* Waseem Gill */),  -- id 16
 ('Junaid', 'Cheema', 'Yaqoob Cheema', '35201-4000629-7', 'MALE', '1987-09-03', 'Village Gondal', 'Sialkot', '0311-2000017', CURRENT_DATE - 450  /* Junaid Cheema */),  -- id 17
 ('Asad', 'Niazi', 'Habib Niazi', '35201-4000666-8', 'MALE', '1994-04-21', 'Mohalla Paka Garha', 'Sialkot', '0311-2000018', CURRENT_DATE - 420  /* Asad Niazi */),  -- id 18
 ('Haroon', 'Bhatti', 'Rafiq Bhatti', '35201-4000703-9', 'MALE', '1983-11-29', 'Street 5, Cantt', 'Sialkot', '0311-2000019', CURRENT_DATE - 1000  /* Haroon Bhatti */),  -- id 19
 ('Saad', 'Ansari', 'Khalid Ansari', '35201-4000740-0', 'MALE', '1997-02-08', 'Mohalla Kashmiri', 'Sialkot', NULL, CURRENT_DATE - 180  /* Saad Ansari */),  -- id 20
 ('Danish', 'Iqbal', 'Javed Iqbal', '35201-4000777-1', 'MALE', '1985-07-15', 'Village Ugoki', 'Sialkot', '0311-2000021', CURRENT_DATE - 600  /* Danish Iqbal */),  -- id 21
 ('Farhan', 'Baig', 'Mubarak Baig', '35201-4000814-2', 'MALE', '1992-10-26', 'Street 2, Model Town', 'Sialkot', '0311-2000022', CURRENT_DATE - 75  /* Farhan Baig */),  -- id 22
 ('Sana', 'Iqbal', 'Muhammad Iqbal', '35201-4000851-3', 'FEMALE', '1991-07-19', 'Flat 6, Gulshan', 'Lahore', '0312-2000023', CURRENT_DATE - 340  /* Sana Iqbal */),  -- id 23
 ('Maryam', 'Butt', 'Latif Butt', '35201-4000888-4', 'FEMALE', '1995-03-02', 'House 21, Garden Town', 'Lahore', '0312-2000024', CURRENT_DATE - 310  /* Maryam Butt */),  -- id 24
 ('Hina', 'Chaudhry', 'Riaz Chaudhry', '35201-4000925-5', 'FEMALE', '1988-12-12', 'Street 9, Allama Iqbal Town', 'Lahore', NULL, CURRENT_DATE - 220  /* Hina Chaudhry */),  -- id 25
 ('Rabia', 'Khan', 'Salim Khan', '35201-4000962-6', 'FEMALE', '1994-06-30', 'Block D, Township', 'Lahore', '0312-2000026', CURRENT_DATE - 200  /* Rabia Khan */),  -- id 26
 ('Saba', 'Rana', 'Zafar Rana', '35201-4000999-7', 'FEMALE', '1990-09-09', 'Mohalla Gulberg II', 'Lahore', '0312-2000027', CURRENT_DATE - 500  /* Saba Rana */),  -- id 27
 ('Iqra', 'Gill', 'Nadeem Gill', '35201-4001036-8', 'FEMALE', '1998-01-25', 'Street 14, Wapda Town', 'Lahore', '0312-2000028', CURRENT_DATE - 45  /* Iqra Gill */);  -- id 28

-- Cells (22)
INSERT INTO cell (prison_id, cell_no, cell_type, max_capacity, cell_status) VALUES
 (1, 101, 'Single', 1, 'Available'),  -- id 1
 (1, 102, 'Shared', 4, 'Available'),  -- id 2
 (1, 201, 'Barrack', 12, 'Available'),  -- id 3
 (1, 202, 'Isolation', 1, 'Maintenance'),  -- id 4
 (1, 301, 'Medical', 3, 'Available'),  -- id 5
 (2, 1, 'Shared', 4, 'Available'),  -- id 6
 (2, 2, 'Single', 1, 'Available'),  -- id 7
 (2, 3, 'Barrack', 10, 'Available'),  -- id 8
 (1, 103, 'Shared', 4, 'Available'),  -- id 9
 (1, 104, 'Shared', 4, 'Available'),  -- id 10
 (1, 203, 'Barrack', 12, 'Available'),  -- id 11
 (1, 204, 'Isolation', 1, 'Available'),  -- id 12
 (1, 302, 'Medical', 3, 'Available'),  -- id 13
 (2, 4, 'Shared', 4, 'Available'),  -- id 14
 (2, 5, 'Single', 1, 'Available'),  -- id 15
 (2, 6, 'Isolation', 1, 'Available'),  -- id 16
 (3, 1, 'Single', 1, 'Available'),  -- id 17
 (3, 2, 'Shared', 4, 'Available'),  -- id 18
 (3, 3, 'Shared', 4, 'Available'),  -- id 19
 (3, 4, 'Barrack', 8, 'Available'),  -- id 20
 (3, 5, 'Medical', 2, 'Available'),  -- id 21
 (3, 6, 'Isolation', 1, 'Maintenance');  -- id 22

-- Admissions (a prisoner who comes back gets a new row)
INSERT INTO prisoner_admission (prisoner_id, prison_id, received_by, admission_date, admission_reason, admission_status, release_date, release_type) VALUES
 (1, 1, 3, CURRENT_DATE - 650, 'Convicted', 'In Custody', NULL, NULL),  -- id 1
 (2, 1, 3, CURRENT_DATE - 500, 'Remand', 'In Custody', NULL, NULL),  -- id 2
 (3, 1, 4, CURRENT_DATE - 330, 'Convicted', 'In Custody', NULL, NULL),  -- id 3
 (4, 2, 5, CURRENT_DATE - 700, 'Convicted', 'In Custody', NULL, NULL),  -- id 4
 (5, 2, 5, CURRENT_DATE - 260, 'Remand', 'In Custody', NULL, NULL),  -- id 5
 (6, 1, 4, CURRENT_DATE - 900, 'Convicted', 'Released', CURRENT_DATE - 300, 'Sentence completed'),  -- id 6
 (7, 1, 4, CURRENT_DATE - 210, 'Remand', 'In Custody', NULL, NULL),  -- id 7
 (8, 2, 5, CURRENT_DATE - 1200, 'Convicted', 'Released', CURRENT_DATE - 800, 'Parole'),  -- id 8
 (8, 2, 5, CURRENT_DATE - 100, 'Re-arrest', 'In Custody', NULL, NULL),  -- id 9
 (9, 1, 7, CURRENT_DATE - 400, 'Convicted', 'In Custody', NULL, NULL),  -- id 10
 (10, 1, 3, CURRENT_DATE - 380, 'Remand', 'In Custody', NULL, NULL),  -- id 11
 (11, 1, 13, CURRENT_DATE - 300, 'Convicted', 'In Custody', NULL, NULL),  -- id 12
 (12, 1, 3, CURRENT_DATE - 1100, 'Convicted', 'Released', CURRENT_DATE - 700, 'Sentence completed'),  -- id 13
 (12, 1, 7, CURRENT_DATE - 150, 'Re-arrest', 'In Custody', NULL, NULL),  -- id 14
 (13, 1, 7, CURRENT_DATE - 120, 'Remand', 'In Custody', NULL, NULL),  -- id 15
 (14, 1, 13, CURRENT_DATE - 90, 'Remand', 'In Custody', NULL, NULL),  -- id 16
 (15, 1, 3, CURRENT_DATE - 800, 'Convicted', 'Released', CURRENT_DATE - 200, 'Bail'),  -- id 17
 (16, 1, 7, CURRENT_DATE - 60, 'Remand', 'In Custody', NULL, NULL),  -- id 18
 (17, 2, 9, CURRENT_DATE - 450, 'Convicted', 'In Custody', NULL, NULL),  -- id 19
 (18, 2, 5, CURRENT_DATE - 420, 'Convicted', 'In Custody', NULL, NULL),  -- id 20
 (19, 2, 11, CURRENT_DATE - 1000, 'Convicted', 'Released', CURRENT_DATE - 650, 'Parole'),  -- id 21
 (19, 2, 9, CURRENT_DATE - 200, 'Re-arrest', 'In Custody', NULL, NULL),  -- id 22
 (20, 2, 9, CURRENT_DATE - 180, 'Remand', 'In Custody', NULL, NULL),  -- id 23
 (21, 2, 11, CURRENT_DATE - 600, 'Convicted', 'Released', CURRENT_DATE - 250, 'Sentence completed'),  -- id 24
 (22, 2, 5, CURRENT_DATE - 75, 'Remand', 'In Custody', NULL, NULL),  -- id 25
 (23, 3, 8, CURRENT_DATE - 340, 'Convicted', 'In Custody', NULL, NULL),  -- id 26
 (24, 3, 10, CURRENT_DATE - 310, 'Remand', 'In Custody', NULL, NULL),  -- id 27
 (25, 3, 12, CURRENT_DATE - 220, 'Convicted', 'In Custody', NULL, NULL),  -- id 28
 (26, 3, 8, CURRENT_DATE - 200, 'Remand', 'In Custody', NULL, NULL),  -- id 29
 (27, 3, 14, CURRENT_DATE - 500, 'Convicted', 'Released', CURRENT_DATE - 120, 'Acquitted'),  -- id 30
 (28, 3, 10, CURRENT_DATE - 45, 'Remand', 'In Custody', NULL, NULL);  -- id 31

-- Cell assignments (one active cell per prisoner in custody)
INSERT INTO cell_assignment (prisoner_id, cell_id, assign_date, end_date, assign_status) VALUES
 (1, 2, CURRENT_DATE - 650, NULL, 'Active'),  -- id 1
 (2, 2, CURRENT_DATE - 500, NULL, 'Active'),  -- id 2
 (3, 1, CURRENT_DATE - 330, NULL, 'Active'),  -- id 3
 (4, 6, CURRENT_DATE - 700, NULL, 'Active'),  -- id 4
 (5, 6, CURRENT_DATE - 260, NULL, 'Active'),  -- id 5
 (6, 3, CURRENT_DATE - 900, CURRENT_DATE - 300, 'Ended'),  -- id 6
 (7, 5, CURRENT_DATE - 210, NULL, 'Active'),  -- id 7
 (8, 8, CURRENT_DATE - 1200, CURRENT_DATE - 800, 'Ended'),  -- id 8
 (8, 7, CURRENT_DATE - 100, NULL, 'Active'),  -- id 9
 (9, 9, CURRENT_DATE - 400, CURRENT_DATE - 250, 'Ended'),  -- id 10
 (9, 3, CURRENT_DATE - 250, NULL, 'Active'),  -- id 11
 (10, 3, CURRENT_DATE - 380, NULL, 'Active'),  -- id 12
 (11, 9, CURRENT_DATE - 300, NULL, 'Active'),  -- id 13
 (12, 10, CURRENT_DATE - 1100, CURRENT_DATE - 700, 'Ended'),  -- id 14
 (12, 9, CURRENT_DATE - 150, NULL, 'Active'),  -- id 15
 (13, 9, CURRENT_DATE - 120, NULL, 'Active'),  -- id 16
 (14, 10, CURRENT_DATE - 90, NULL, 'Active'),  -- id 17
 (15, 11, CURRENT_DATE - 800, CURRENT_DATE - 200, 'Ended'),  -- id 18
 (16, 10, CURRENT_DATE - 60, CURRENT_DATE - 20, 'Ended'),  -- id 19
 (16, 12, CURRENT_DATE - 20, NULL, 'Active'),  -- id 20
 (17, 8, CURRENT_DATE - 450, NULL, 'Active'),  -- id 21
 (18, 8, CURRENT_DATE - 420, NULL, 'Active'),  -- id 22
 (19, 14, CURRENT_DATE - 1000, CURRENT_DATE - 650, 'Ended'),  -- id 23
 (19, 14, CURRENT_DATE - 200, NULL, 'Active'),  -- id 24
 (20, 14, CURRENT_DATE - 180, NULL, 'Active'),  -- id 25
 (21, 15, CURRENT_DATE - 600, CURRENT_DATE - 250, 'Ended'),  -- id 26
 (22, 15, CURRENT_DATE - 75, NULL, 'Active'),  -- id 27
 (23, 18, CURRENT_DATE - 340, NULL, 'Active'),  -- id 28
 (24, 18, CURRENT_DATE - 310, NULL, 'Active'),  -- id 29
 (25, 19, CURRENT_DATE - 220, NULL, 'Active'),  -- id 30
 (26, 19, CURRENT_DATE - 200, NULL, 'Active'),  -- id 31
 (27, 17, CURRENT_DATE - 500, CURRENT_DATE - 120, 'Ended'),  -- id 32
 (28, 20, CURRENT_DATE - 45, NULL, 'Active');  -- id 33

-- Criminal cases
INSERT INTO criminal_case (prisoner_id, court_id, case_no, filing_date, case_status, case_description) VALUES
 (1, 1, 'CR-2024-0101', CURRENT_DATE - 700, 'Closed', 'Armed robbery at a retail shop.'),  -- id 1
 (2, 1, 'CR-2024-0245', CURRENT_DATE - 520, 'Ongoing', 'Fraud involving forged cheques.'),  -- id 2
 (3, 1, 'CR-2025-0017', CURRENT_DATE - 350, 'Closed', 'Cyber fraud on an online marketplace.'),  -- id 3
 (4, 2, 'CR-2023-0388', CURRENT_DATE - 720, 'Appealed', 'Assault causing serious injury.'),  -- id 4
 (5, 2, 'CR-2025-0120', CURRENT_DATE - 280, 'Ongoing', 'Theft of vehicle parts.'),  -- id 5
 (7, 3, 'CR-2025-0302', CURRENT_DATE - 230, 'Ongoing', 'Drug possession.'),  -- id 6
 (8, 2, 'CR-2022-0457', CURRENT_DATE - 1250, 'Closed', 'Burglary at a warehouse.'),  -- id 7
 (8, 2, 'CR-2026-0033', CURRENT_DATE - 110, 'Ongoing', 'Theft after release on parole.'),  -- id 8
 (6, 1, 'CR-2021-0719', CURRENT_DATE - 950, 'Closed', 'Fraud and forgery of land records.'),  -- id 9
 (9, 1, 'CR-2025-0144', CURRENT_DATE - 410, 'Closed', 'Extortion from shop owners.'),  -- id 10
 (10, 4, 'CR-2025-0201', CURRENT_DATE - 385, 'Ongoing', 'Assault during a dispute.'),  -- id 11
 (11, 1, 'CR-2025-0188', CURRENT_DATE - 310, 'Closed', 'Money laundering through a trading firm.'),  -- id 12
 (12, 1, 'CR-2022-0390', CURRENT_DATE - 1120, 'Closed', 'Theft and burglary.'),  -- id 13
 (12, 4, 'CR-2026-0050', CURRENT_DATE - 155, 'Ongoing', 'Repeat burglary.'),  -- id 14
 (13, 4, 'CR-2026-0061', CURRENT_DATE - 125, 'Ongoing', 'Hacking into an online account.'),  -- id 15
 (14, 4, 'CR-2026-0070', CURRENT_DATE - 95, 'Ongoing', 'Forged identity documents.'),  -- id 16
 (15, 1, 'CR-2023-0512', CURRENT_DATE - 820, 'Closed', 'Arson of a commercial building.'),  -- id 17
 (16, 4, 'CR-2026-0082', CURRENT_DATE - 62, 'Ongoing', 'Assault on a police officer.'),  -- id 18
 (17, 2, 'CR-2024-0333', CURRENT_DATE - 460, 'Closed', 'Robbery on a highway.'),  -- id 19
 (18, 2, 'CR-2024-0345', CURRENT_DATE - 425, 'Appealed', 'Drug possession with intent to sell.'),  -- id 20
 (19, 2, 'CR-2022-0288', CURRENT_DATE - 1010, 'Closed', 'Theft of livestock.'),  -- id 21
 (19, 2, 'CR-2026-0027', CURRENT_DATE - 205, 'Ongoing', 'Fraud against a farmers cooperative.'),  -- id 22
 (20, 2, 'CR-2025-0398', CURRENT_DATE - 185, 'Ongoing', 'Kidnapping.'),  -- id 23
 (21, 2, 'CR-2023-0210', CURRENT_DATE - 610, 'Closed', 'Fraud.'),  -- id 24
 (22, 2, 'CR-2026-0090', CURRENT_DATE - 78, 'Ongoing', 'Burglary of a shop.'),  -- id 25
 (23, 1, 'CR-2025-0127', CURRENT_DATE - 345, 'Closed', 'Online fraud against investors.'),  -- id 26
 (24, 5, 'CR-2025-0222', CURRENT_DATE - 315, 'Ongoing', 'Theft in a shopping mall.'),  -- id 27
 (25, 5, 'CR-2025-0176', CURRENT_DATE - 225, 'Closed', 'Forged educational certificates.'),  -- id 28
 (26, 5, 'CR-2025-0245', CURRENT_DATE - 205, 'Ongoing', 'Drug possession.'),  -- id 29
 (27, 5, 'CR-2024-0301', CURRENT_DATE - 505, 'Closed', 'Fraud case ending in acquittal.'),  -- id 30
 (28, 5, 'CR-2026-0102', CURRENT_DATE - 48, 'Ongoing', 'Theft.');  -- id 31

-- Crimes in each case (one case can have several crimes)
INSERT INTO case_crime (case_id, crime_id) VALUES
(1, 2), (2, 3), (2, 7), (3, 5), (3, 3), (4, 4), (5, 1), (6, 6), (7, 8), (8, 1), (9, 3), (9, 7), (10, 10), (11, 4), (12, 11), (12, 3), (13, 1), (13, 8), (14, 8), (15, 5), (16, 7), (17, 12), (18, 4), (19, 2), (20, 6), (21, 1), (22, 3), (23, 9), (24, 3), (25, 8), (26, 5), (26, 3), (27, 1), (28, 7), (29, 6), (30, 3), (31, 1);

-- Court hearings
INSERT INTO court_hearing (case_id, court_id, hearing_date, hearing_result, judge_name, next_hearing_date) VALUES
 (1, 1, CURRENT_DATE - 690, 'Charges framed', 'Justice A. Qadir', CURRENT_DATE - 640),
 (1, 1, CURRENT_DATE - 640, 'Verdict delivered', 'Justice A. Qadir', NULL),
 (2, 1, CURRENT_DATE - 20, 'Evidence presented', 'Justice M. Hashmi', CURRENT_DATE + 5),
 (2, 1, CURRENT_DATE + 5, NULL, 'Justice M. Hashmi', NULL),
 (3, 1, CURRENT_DATE - 348, 'Charges framed', 'Justice M. Hashmi', CURRENT_DATE - 344),
 (3, 1, CURRENT_DATE - 344, 'Verdict delivered', 'Justice M. Hashmi', NULL),
 (4, 2, CURRENT_DATE - 715, 'Charges framed', 'Judge S. Nawaz', CURRENT_DATE - 710),
 (4, 2, CURRENT_DATE - 710, 'Verdict delivered', 'Judge S. Nawaz', NULL),
 (4, 3, CURRENT_DATE + 18, NULL, 'Justice R. Anjum', NULL),
 (5, 2, CURRENT_DATE - 60, 'Charges framed', 'Judge S. Nawaz', CURRENT_DATE + 2),
 (5, 2, CURRENT_DATE + 2, NULL, 'Judge S. Nawaz', NULL),
 (6, 3, CURRENT_DATE - 100, 'Charges framed', 'Justice R. Anjum', CURRENT_DATE + 9),
 (6, 3, CURRENT_DATE + 9, NULL, 'Justice R. Anjum', NULL),
 (7, 2, CURRENT_DATE - 1245, 'Charges framed', 'Judge S. Nawaz', CURRENT_DATE - 1190),
 (7, 2, CURRENT_DATE - 1190, 'Verdict delivered', 'Judge S. Nawaz', NULL),
 (8, 2, CURRENT_DATE - 50, 'Bail refused', 'Judge S. Nawaz', CURRENT_DATE + 3),
 (8, 2, CURRENT_DATE + 3, NULL, 'Judge S. Nawaz', NULL),
 (9, 1, CURRENT_DATE - 945, 'Charges framed', 'Justice A. Qadir', CURRENT_DATE - 900),
 (9, 1, CURRENT_DATE - 900, 'Verdict delivered', 'Justice A. Qadir', NULL),
 (10, 1, CURRENT_DATE - 400, 'Charges framed', 'Justice M. Hashmi', CURRENT_DATE - 340),
 (10, 1, CURRENT_DATE - 340, 'Verdict delivered', 'Justice M. Hashmi', NULL),
 (11, 4, CURRENT_DATE - 120, 'Charges framed', 'Judge T. Mansoor', CURRENT_DATE + 6),
 (11, 4, CURRENT_DATE + 6, NULL, 'Judge T. Mansoor', NULL),
 (12, 1, CURRENT_DATE - 300, 'Charges framed', 'Justice M. Hashmi', CURRENT_DATE - 250),
 (12, 1, CURRENT_DATE - 250, 'Verdict delivered', 'Justice M. Hashmi', NULL),
 (13, 1, CURRENT_DATE - 1110, 'Charges framed', 'Justice A. Qadir', CURRENT_DATE - 1060),
 (13, 1, CURRENT_DATE - 1060, 'Verdict delivered', 'Justice A. Qadir', NULL),
 (14, 4, CURRENT_DATE - 90, 'Charges framed', 'Judge T. Mansoor', CURRENT_DATE + 14),
 (14, 4, CURRENT_DATE + 14, NULL, 'Judge T. Mansoor', NULL),
 (15, 4, CURRENT_DATE - 70, 'Charges framed', 'Judge T. Mansoor', CURRENT_DATE + 1),
 (15, 4, CURRENT_DATE + 1, NULL, 'Judge T. Mansoor', NULL),
 (16, 4, CURRENT_DATE - 40, 'Evidence presented', 'Judge T. Mansoor', CURRENT_DATE + 21),
 (16, 4, CURRENT_DATE + 21, NULL, 'Judge T. Mansoor', NULL),
 (17, 1, CURRENT_DATE - 810, 'Charges framed', 'Justice A. Qadir', CURRENT_DATE - 760),
 (17, 1, CURRENT_DATE - 760, 'Verdict delivered', 'Justice A. Qadir', NULL),
 (18, 4, CURRENT_DATE - 30, 'Charges framed', 'Judge T. Mansoor', CURRENT_DATE + 40),
 (18, 4, CURRENT_DATE + 40, NULL, 'Judge T. Mansoor', NULL),
 (19, 2, CURRENT_DATE - 455, 'Charges framed', 'Judge S. Nawaz', CURRENT_DATE - 400),
 (19, 2, CURRENT_DATE - 400, 'Verdict delivered', 'Judge S. Nawaz', NULL),
 (20, 2, CURRENT_DATE - 420, 'Charges framed', 'Judge S. Nawaz', CURRENT_DATE - 380),
 (20, 2, CURRENT_DATE - 380, 'Verdict delivered', 'Judge S. Nawaz', NULL),
 (20, 3, CURRENT_DATE + 25, NULL, 'Justice R. Anjum', NULL),
 (21, 2, CURRENT_DATE - 1000, 'Charges framed', 'Judge S. Nawaz', CURRENT_DATE - 960),
 (21, 2, CURRENT_DATE - 960, 'Verdict delivered', 'Judge S. Nawaz', NULL),
 (22, 2, CURRENT_DATE - 100, 'Evidence presented', 'Judge S. Nawaz', CURRENT_DATE + 8),
 (22, 2, CURRENT_DATE + 8, NULL, 'Judge S. Nawaz', NULL),
 (23, 2, CURRENT_DATE - 90, 'Charges framed', 'Judge S. Nawaz', CURRENT_DATE + 30),
 (23, 2, CURRENT_DATE + 30, NULL, 'Judge S. Nawaz', NULL),
 (24, 2, CURRENT_DATE - 600, 'Charges framed', 'Judge S. Nawaz', CURRENT_DATE - 560),
 (24, 2, CURRENT_DATE - 560, 'Verdict delivered', 'Judge S. Nawaz', NULL),
 (25, 2, CURRENT_DATE - 30, 'Charges framed', 'Judge S. Nawaz', CURRENT_DATE + 11),
 (25, 2, CURRENT_DATE + 11, NULL, 'Judge S. Nawaz', NULL),
 (26, 1, CURRENT_DATE - 340, 'Charges framed', 'Justice M. Hashmi', CURRENT_DATE - 300),
 (26, 1, CURRENT_DATE - 300, 'Verdict delivered', 'Justice M. Hashmi', NULL),
 (27, 5, CURRENT_DATE - 150, 'Evidence presented', 'Judge N. Cheema', CURRENT_DATE + 4),
 (27, 5, CURRENT_DATE + 4, NULL, 'Judge N. Cheema', NULL),
 (28, 5, CURRENT_DATE - 220, 'Charges framed', 'Judge N. Cheema', CURRENT_DATE - 180),
 (28, 5, CURRENT_DATE - 180, 'Verdict delivered', 'Judge N. Cheema', NULL),
 (29, 5, CURRENT_DATE - 100, 'Charges framed', 'Judge N. Cheema', CURRENT_DATE + 16),
 (29, 5, CURRENT_DATE + 16, NULL, 'Judge N. Cheema', NULL),
 (30, 5, CURRENT_DATE - 500, 'Charges framed', 'Judge N. Cheema', CURRENT_DATE - 125),
 (30, 5, CURRENT_DATE - 300, 'Evidence presented', 'Judge N. Cheema', CURRENT_DATE - 125),
 (30, 5, CURRENT_DATE - 125, 'Acquitted', 'Judge N. Cheema', NULL),
 (31, 5, CURRENT_DATE - 20, 'Charges framed', 'Judge N. Cheema', CURRENT_DATE + 7),
 (31, 5, CURRENT_DATE + 7, NULL, 'Judge N. Cheema', NULL);

-- Sentences (one per case)
INSERT INTO sentence (case_id, sentence_type, duration_months, start_date, end_date) VALUES
 (1, 'Imprisonment', 60, CURRENT_DATE - 640, CURRENT_DATE + 1185),
 (3, 'Fine and imprisonment', 12, CURRENT_DATE - 344, CURRENT_DATE + 21),
 (4, 'Imprisonment', 24, CURRENT_DATE - 710, CURRENT_DATE + 26),
 (7, 'Imprisonment', 13, CURRENT_DATE - 1190, CURRENT_DATE - 800),
 (9, 'Imprisonment', 20, CURRENT_DATE - 900, CURRENT_DATE - 300),
 (10, 'Imprisonment', 30, CURRENT_DATE - 340, CURRENT_DATE + 560),
 (12, 'Imprisonment', 9, CURRENT_DATE - 250, CURRENT_DATE + 12),
 (13, 'Imprisonment', 12, CURRENT_DATE - 1060, CURRENT_DATE - 700),
 (17, 'Imprisonment', 36, CURRENT_DATE - 760, CURRENT_DATE + 320),
 (19, 'Imprisonment', 48, CURRENT_DATE - 400, CURRENT_DATE + 1060),
 (20, 'Imprisonment', 24, CURRENT_DATE - 380, CURRENT_DATE + 350),
 (21, 'Imprisonment', 12, CURRENT_DATE - 960, CURRENT_DATE - 650),
 (24, 'Imprisonment', 10, CURRENT_DATE - 560, CURRENT_DATE - 250),
 (26, 'Imprisonment', 11, CURRENT_DATE - 300, CURRENT_DATE + 28),
 (28, 'Imprisonment', 12, CURRENT_DATE - 180, CURRENT_DATE + 185);

-- Visitors (family members and lawyers)
INSERT INTO visitor (first_name, last_name, cnic, contact_no, address) VALUES
 ('Rashid', 'Siddiqui', '35202-1111111-1', '0321-1000001', 'House 12, Gulberg, Lahore'  /* rashid */),  -- id 1
 ('Ayesha', 'Mehmood', '35202-2222222-2', '0321-1000002', 'Street 4, Model Town, Lahore'  /* ayesha */),  -- id 2
 ('Tariq', 'Qureshi', '35202-3333333-3', '0321-1000003', 'Flat 3, Johar Town, Lahore'  /* tariq_q */),  -- id 3
 ('Naveed', 'Iqbal', '35202-4444444-4', '0321-1000004', 'Chamber 7, District Courts, Sialkot'  /* naveed_l */),  -- id 4
 ('Mariam', 'Raza', '35202-5555555-5', NULL, 'Mohalla Qila, Sialkot'  /* mariam */),  -- id 5
 ('Nazir', 'Butt', '35202-5000246-6', '0321-1000006', 'House 45, Ichra, Lahore'  /* nazir */),  -- id 6
 ('Shabana', 'Butt', '35202-5000287-7', '0321-1000007', 'House 45, Ichra, Lahore'  /* shabana */),  -- id 7
 ('Rubab', 'Awan', '35202-5000328-8', '0321-1000008', 'Block B, Faisal Town, Lahore'  /* rubab */),  -- id 8
 ('Abdul', 'Malik', '35202-5000369-9', '0321-1000009', 'Mohalla Islampura, Lahore'  /* abdul */),  -- id 9
 ('Sumaira', 'Malik', '35202-5000410-0', '0321-1000010', 'Mohalla Islampura, Lahore'  /* sumaira */),  -- id 10
 ('Noman', 'Khan', '35202-5000451-1', '0321-1000011', 'House 8, Shalimar, Lahore'  /* noman */),  -- id 11
 ('Farah', 'Naz', '35202-5000492-2', '0321-1000012', 'Chamber 3, Lahore High Court Bar, Lahore'  /* farah_l */),  -- id 12
 ('Anwar', 'Gill', '35202-5000533-3', '0321-1000013', 'Street 11, Baghbanpura, Lahore'  /* anwar */),  -- id 13
 ('Yaqoob', 'Cheema', '35202-5000574-4', '0321-1000014', 'Village Gondal, Sialkot'  /* yaqoob */),  -- id 14
 ('Samina', 'Cheema', '35202-5000615-5', '0321-1000015', 'Village Gondal, Sialkot'  /* samina */),  -- id 15
 ('Habib', 'Niazi', '35202-5000656-6', '0321-1000016', 'Mohalla Paka Garha, Sialkot'  /* habib */),  -- id 16
 ('Rafiq', 'Bhatti', '35202-5000697-7', '0321-1000017', 'Street 5, Cantt, Sialkot'  /* rafiq */),  -- id 17
 ('Shazia', 'Bhatti', '35202-5000738-8', '0321-1000018', 'Street 5, Cantt, Sialkot'  /* shazia */),  -- id 18
 ('Khalid', 'Ansari', '35202-5000779-9', '0321-1000019', 'Mohalla Kashmiri, Sialkot'  /* khalid */),  -- id 19
 ('Mubarak', 'Baig', '35202-5000820-0', '0321-1000020', 'Street 2, Model Town, Sialkot'  /* mubarak */),  -- id 20
 ('Muhammad', 'Iqbal', '35202-5000861-1', '0321-1000021', 'Flat 6, Gulshan, Lahore'  /* muhammad */),  -- id 21
 ('Latif', 'Butt', '35202-5000902-2', '0321-1000022', 'House 21, Garden Town, Lahore'  /* latif */),  -- id 22
 ('Faizan', 'Ahmed', '35202-5000943-3', '0321-1000023', 'House 9, Johar Town, Lahore'  /* faizan */),  -- id 23
 ('Riaz', 'Chaudhry', '35202-5000984-4', '0321-1000024', 'Street 9, Allama Iqbal Town, Lahore'  /* riaz */),  -- id 24
 ('Salim', 'Khan', '35202-5001025-5', '0321-1000025', 'Block D, Township, Lahore'  /* salim */),  -- id 25
 ('Bushra', 'Khan', '35202-5001066-6', '0321-1000026', 'Block D, Township, Lahore'  /* bushra */),  -- id 26
 ('Nadeem', 'Gill', '35202-5001107-7', '0321-1000027', 'Street 14, Wapda Town, Lahore'  /* nadeem */),  -- id 27
 ('Sidra', 'Gill', '35202-5001148-8', '0321-1000028', 'Street 14, Wapda Town, Lahore'  /* sidra */),  -- id 28
 ('Hamza', 'Mehmood', '35202-5001189-9', '0321-1000029', 'Street 4, Model Town, Lahore'  /* hamza */),  -- id 29
 ('Sadia', 'Siddiqui', '35202-5001230-0', '0321-1000030', 'House 12, Gulberg, Lahore'  /* sadia */),  -- id 30
 ('Raza', 'Hussain', '35202-5001271-1', '0321-1000031', 'Mohalla Qila, Sialkot'  /* raza_h */),  -- id 31
 ('Ahmed', 'Khan', '35202-5001312-2', '0321-1000032', 'Village Dhodha, Sialkot'  /* ahmed_k */),  -- id 32
 ('Imtiaz', 'Gondal', '35202-5001353-3', '0321-1000033', 'Chamber 12, District Courts, Sialkot'  /* imtiaz_l */);  -- id 33

-- Visits (only prisoners in custody; spouse and family names match the relation)
INSERT INTO visit (prisoner_id, visitor_id, staff_id, visit_date, visit_time, relation, visit_status) VALUES
 (1, 1, 3, CURRENT_DATE - 12, '10:00', 'Father', 'Completed'),
 (2, 2, 3, CURRENT_DATE - 9, '11:30', 'Spouse', 'Completed'),
 (3, 3, 4, CURRENT_DATE - 5, '14:00', 'Father', 'Completed'),
 (4, 4, 5, CURRENT_DATE - 3, '09:30', 'Lawyer', 'Completed'),
 (4, 5, 5, CURRENT_DATE + 1, '10:30', 'Sister', 'Scheduled'),
 (1, 4, 3, CURRENT_DATE + 2, '12:00', 'Lawyer', 'Scheduled'),
 (2, 2, 3, CURRENT_DATE - 1, '15:00', 'Spouse', 'Cancelled'),
 (1, 30, 3, CURRENT_DATE - 30, '11:00', 'Sister', 'Completed'),
 (2, 29, 3, CURRENT_DATE - 22, '10:00', 'Brother', 'Completed'),
 (4, 31, 5, CURRENT_DATE - 18, '09:00', 'Father', 'Completed'),
 (5, 32, 5, CURRENT_DATE - 14, '10:30', 'Father', 'Completed'),
 (5, 4, 5, CURRENT_DATE + 10, '13:00', 'Lawyer', 'Scheduled'),
 (9, 6, 7, CURRENT_DATE - 20, '10:00', 'Father', 'Completed'),
 (9, 7, 7, CURRENT_DATE - 6, '11:00', 'Mother', 'Completed'),
 (9, 6, 7, CURRENT_DATE + 3, '10:30', 'Father', 'Scheduled'),
 (11, 8, 13, CURRENT_DATE - 15, '14:00', 'Spouse', 'Completed'),
 (11, 8, 13, CURRENT_DATE + 5, '14:30', 'Spouse', 'Scheduled'),
 (12, 9, 3, CURRENT_DATE - 11, '09:30', 'Father', 'Completed'),
 (12, 10, 3, CURRENT_DATE - 4, '12:30', 'Sister', 'Completed'),
 (12, 12, 3, CURRENT_DATE + 8, '11:00', 'Lawyer', 'Scheduled'),
 (13, 11, 7, CURRENT_DATE - 9, '10:15', 'Father', 'Completed'),
 (13, 33, 7, CURRENT_DATE + 6, '15:00', 'Lawyer', 'Scheduled'),
 (16, 13, 13, CURRENT_DATE - 3, '10:00', 'Father', 'Completed'),
 (17, 14, 9, CURRENT_DATE - 25, '10:00', 'Father', 'Completed'),
 (17, 15, 9, CURRENT_DATE - 10, '11:30', 'Mother', 'Completed'),
 (18, 16, 5, CURRENT_DATE - 16, '09:45', 'Father', 'Completed'),
 (18, 16, 5, CURRENT_DATE - 2, '09:45', 'Father', 'Cancelled'),
 (19, 17, 11, CURRENT_DATE - 21, '10:00', 'Father', 'Completed'),
 (19, 18, 11, CURRENT_DATE - 7, '13:30', 'Spouse', 'Completed'),
 (19, 18, 11, CURRENT_DATE + 4, '13:30', 'Spouse', 'Scheduled'),
 (20, 19, 9, CURRENT_DATE - 13, '11:15', 'Father', 'Completed'),
 (22, 20, 9, CURRENT_DATE - 5, '10:00', 'Father', 'Completed'),
 (22, 33, 9, CURRENT_DATE + 9, '12:00', 'Lawyer', 'Scheduled'),
 (23, 21, 8, CURRENT_DATE - 19, '10:00', 'Father', 'Completed'),
 (24, 22, 10, CURRENT_DATE - 17, '10:30', 'Father', 'Completed'),
 (24, 23, 10, CURRENT_DATE - 8, '14:00', 'Spouse', 'Completed'),
 (24, 23, 10, CURRENT_DATE + 7, '14:00', 'Spouse', 'Scheduled'),
 (25, 24, 12, CURRENT_DATE - 12, '11:00', 'Father', 'Completed'),
 (26, 25, 8, CURRENT_DATE - 23, '10:30', 'Father', 'Completed'),
 (26, 26, 8, CURRENT_DATE - 6, '11:30', 'Mother', 'Completed'),
 (28, 27, 14, CURRENT_DATE - 10, '10:00', 'Father', 'Completed'),
 (28, 28, 14, CURRENT_DATE - 3, '12:00', 'Sister', 'Completed'),
 (28, 12, 14, CURRENT_DATE + 12, '10:30', 'Lawyer', 'Scheduled'),
 (3, 12, 4, CURRENT_DATE + 6, '11:00', 'Lawyer', 'Scheduled');

-- Medical staff
INSERT INTO medical_staff (prison_id, first_name, last_name, specialization, contact_no, qualification) VALUES
 (1, 'Sana', 'Iftikhar', 'General physician', '0331-1000001', 'MBBS'),  -- id 1
 (1, 'Kashif', 'Naeem', 'Psychiatrist', '0331-1000002', 'MBBS, FCPS'),  -- id 2
 (2, 'Hina', 'Baig', 'General physician', '0331-1000003', 'MBBS'),  -- id 3
 (2, 'Rehan', 'Qazi', 'Dentist', '0331-1000004', 'BDS'),  -- id 4
 (3, 'Madiha', 'Aslam', 'Gynecologist', '0331-1000005', 'MBBS, FCPS'),  -- id 5
 (3, 'Nazia', 'Hameed', 'Psychologist', '0331-1000006', 'MSc Psychology');  -- id 6

-- Medical records
INSERT INTO medical_record (prisoner_id, medical_staff_id, examination_date, medical_condition, treatment, medical_notes) VALUES
 (1, 1, CURRENT_DATE - 40, 'Seasonal flu', 'Rest and antibiotics for 5 days', 'Recovered fully'),
 (2, 2, CURRENT_DATE - 30, 'Anxiety', 'Weekly counselling sessions', NULL),
 (3, 1, CURRENT_DATE - 14, 'Back pain', 'Physiotherapy and pain relief', 'Review in 2 weeks'),
 (4, 3, CURRENT_DATE - 7, 'High blood pressure', 'Daily medication', 'Monitor weekly'),
 (1, 1, CURRENT_DATE - 3, 'Dental infection', 'Dental referral', NULL),
 (7, 1, CURRENT_DATE - 60, 'Migraine', 'Pain relief and rest', 'Follow up in a month'),
 (8, 3, CURRENT_DATE - 50, 'Skin infection', 'Antibiotic cream', 'Healed'),
 (9, 1, CURRENT_DATE - 45, 'Back pain', 'Physiotherapy', NULL),
 (10, 2, CURRENT_DATE - 35, 'Insomnia', 'Sleep hygiene counselling', NULL),
 (11, 1, CURRENT_DATE - 28, 'High blood pressure', 'Daily medication', 'Monitor weekly'),
 (12, 2, CURRENT_DATE - 25, 'Anxiety', 'Weekly counselling sessions', NULL),
 (13, 1, CURRENT_DATE - 18, 'Seasonal flu', 'Rest and fluids', NULL),
 (14, 1, CURRENT_DATE - 10, 'Allergic rash', 'Antihistamines', 'Avoid dust'),
 (16, 2, CURRENT_DATE - 6, 'Stress', 'Counselling referral', 'Isolation review'),
 (17, 3, CURRENT_DATE - 40, 'Diabetes check', 'Diet plan and medication', 'Monthly sugar test'),
 (18, 4, CURRENT_DATE - 32, 'Dental infection', 'Tooth extraction', NULL),
 (19, 3, CURRENT_DATE - 22, 'Asthma', 'Inhaler prescribed', NULL),
 (20, 4, CURRENT_DATE - 15, 'Toothache', 'Filling', NULL),
 (22, 3, CURRENT_DATE - 5, 'Eye strain', 'Reading glasses', 'Eye test done'),
 (23, 6, CURRENT_DATE - 42, 'Anxiety', 'Weekly therapy sessions', NULL),
 (23, 5, CURRENT_DATE - 12, 'Routine check-up', 'General examination', 'All normal'),
 (24, 5, CURRENT_DATE - 36, 'Prenatal check-up', 'Vitamins and monthly review', 'Next review next month'),
 (25, 5, CURRENT_DATE - 29, 'Iron deficiency', 'Iron supplements', NULL),
 (26, 6, CURRENT_DATE - 20, 'Depression', 'Counselling and follow-up', 'Review in 2 weeks'),
 (28, 5, CURRENT_DATE - 8, 'Vaccination', 'Tetanus vaccine given', NULL),
 (25, 5, CURRENT_DATE - 3, 'Migraine', 'Pain relief', NULL),
 (2, 2, CURRENT_DATE - 8, 'Insomnia', 'Sleep hygiene counselling', NULL),
 (4, 3, CURRENT_DATE - 2, 'Knee pain', 'Physiotherapy', 'Review next week'),
 (5, 3, CURRENT_DATE - 16, 'Seasonal flu', 'Rest and fluids', NULL),
 (3, 1, CURRENT_DATE - 5, 'Back pain', 'Physiotherapy', 'Second session');

-- Rehabilitation programs
INSERT INTO rehabilitation_program (program_name, program_type, description, start_date, end_date, program_status) VALUES
 ('Adult Literacy', 'Education', 'Basic reading and writing', CURRENT_DATE - 420, NULL, 'Ongoing'),  -- id 1
 ('Carpentry Workshop', 'Vocational training', 'Furniture making skills', CURRENT_DATE - 270, CURRENT_DATE + 90, 'Ongoing'),  -- id 2
 ('Anger Management', 'Counselling', 'Group counselling', CURRENT_DATE - 570, CURRENT_DATE - 200, 'Completed'),  -- id 3
 ('Computer Basics', 'Skills development', 'Using computers and the internet', CURRENT_DATE - 60, NULL, 'Ongoing'),  -- id 4
 ('Gardening Course', 'Vocational training', 'Starts next month; nobody enrolled yet', CURRENT_DATE + 30, NULL, 'Scheduled'),  -- id 5
 ('Tailoring and Stitching', 'Vocational training', 'Sewing and tailoring skills', CURRENT_DATE - 200, CURRENT_DATE + 160, 'Ongoing'),  -- id 6
 ('Islamic Studies', 'Education', 'Study and discussion circles', CURRENT_DATE - 350, NULL, 'Ongoing'),  -- id 7
 ('Substance Abuse Counselling', 'Counselling', 'Support for prisoners recovering from addiction', CURRENT_DATE - 150, CURRENT_DATE + 60, 'Ongoing');  -- id 8

-- Program enrolments (a prisoner can join each program only once)
INSERT INTO prisoner_program (prisoner_id, program_id, enrollment_date, completion_date, participation_status, grade) VALUES
 (1, 1, CURRENT_DATE - 400, NULL, 'Enrolled', NULL),
 (1, 2, CURRENT_DATE - 260, NULL, 'Enrolled', NULL),
 (2, 3, CURRENT_DATE - 480, CURRENT_DATE - 210, 'Completed', 'A'),
 (4, 1, CURRENT_DATE - 400, NULL, 'Enrolled', NULL),
 (5, 4, CURRENT_DATE - 55, NULL, 'Enrolled', NULL),
 (3, 4, CURRENT_DATE - 54, NULL, 'Dropped', NULL),
 (9, 1, CURRENT_DATE - 300, NULL, 'Enrolled', NULL),
 (10, 2, CURRENT_DATE - 200, NULL, 'Enrolled', NULL),
 (11, 7, CURRENT_DATE - 250, NULL, 'Enrolled', NULL),
 (12, 8, CURRENT_DATE - 90, NULL, 'Enrolled', NULL),
 (13, 4, CURRENT_DATE - 50, NULL, 'Enrolled', NULL),
 (14, 8, CURRENT_DATE - 40, NULL, 'Enrolled', NULL),
 (16, 8, CURRENT_DATE - 30, NULL, 'Enrolled', NULL),
 (17, 1, CURRENT_DATE - 350, CURRENT_DATE - 200, 'Completed', 'B'),
 (17, 7, CURRENT_DATE - 300, NULL, 'Enrolled', NULL),
 (18, 2, CURRENT_DATE - 150, NULL, 'Dropped', NULL),
 (19, 6, CURRENT_DATE - 120, NULL, 'Enrolled', NULL),
 (20, 4, CURRENT_DATE - 55, NULL, 'Enrolled', NULL),
 (22, 2, CURRENT_DATE - 60, NULL, 'Enrolled', NULL),
 (23, 6, CURRENT_DATE - 150, NULL, 'Enrolled', NULL),
 (23, 4, CURRENT_DATE - 50, NULL, 'Enrolled', NULL),
 (24, 6, CURRENT_DATE - 140, CURRENT_DATE - 40, 'Completed', 'A'),
 (25, 7, CURRENT_DATE - 180, NULL, 'Enrolled', NULL),
 (26, 8, CURRENT_DATE - 100, NULL, 'Enrolled', NULL),
 (26, 6, CURRENT_DATE - 90, NULL, 'Enrolled', NULL),
 (28, 4, CURRENT_DATE - 30, NULL, 'Enrolled', NULL),
 (7, 7, CURRENT_DATE - 200, NULL, 'Enrolled', NULL),
 (8, 1, CURRENT_DATE - 80, NULL, 'Enrolled', NULL),
 (8, 8, CURRENT_DATE - 70, NULL, 'Enrolled', NULL),
 (3, 7, CURRENT_DATE - 300, NULL, 'Enrolled', NULL),
 (5, 7, CURRENT_DATE - 240, CURRENT_DATE - 60, 'Completed', 'B');
