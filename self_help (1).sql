-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Host: localhost
-- Generation Time: Sep 11, 2025 at 06:53 AM
-- Server version: 10.4.28-MariaDB
-- PHP Version: 8.2.4

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Database: `self_help`
--

-- --------------------------------------------------------

--
-- Table structure for table `feedbacks`
--

CREATE TABLE `feedbacks` (
  `id` int(11) NOT NULL,
  `member_id` varchar(50) DEFAULT NULL,
  `member_name` varchar(100) DEFAULT NULL,
  `message` text DEFAULT NULL,
  `submitted_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `feedbacks`
--

INSERT INTO `feedbacks` (`id`, `member_id`, `member_name`, `message`, `submitted_at`) VALUES
(1, 'M1002', 'Mohan Ram', 'This is a sample feedback message. The service is very helpful. Thank you!', '2025-07-09 05:20:47'),
(2, 'M1002', 'Kishore', 'this loan for help ful my business', '2025-07-10 09:22:55'),
(3, 'M1002', 'Mohan Ram ', 'your loan transaction are very useful to my business starting', '2025-07-11 08:06:56'),
(4, 'M1002', 'Rohith', 'your loan for very use ful me', '2025-07-25 02:54:29');

-- --------------------------------------------------------

--
-- Table structure for table `loan_applications`
--

CREATE TABLE `loan_applications` (
  `id` int(11) NOT NULL,
  `member_id` varchar(50) NOT NULL,
  `name` varchar(100) NOT NULL,
  `amount` decimal(10,2) NOT NULL,
  `purpose` text NOT NULL,
  `tenure` int(11) NOT NULL,
  `submitted_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `status` varchar(20) DEFAULT 'pending',
  `interest_rate` varchar(10) DEFAULT NULL,
  `approved_at` datetime DEFAULT NULL,
  `loan_id` varchar(50) DEFAULT NULL,
  `final_amount` decimal(10,2) DEFAULT NULL,
  `paid` int(11) DEFAULT 0,
  `paid_amount` decimal(10,2) DEFAULT 0.00,
  `transaction_id` varchar(100) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `loan_applications`
--

INSERT INTO `loan_applications` (`id`, `member_id`, `name`, `amount`, `purpose`, `tenure`, `submitted_at`, `status`, `interest_rate`, `approved_at`, `loan_id`, `final_amount`, `paid`, `paid_amount`, `transaction_id`) VALUES
(7, 'M1002', 'Prashth', 50000.00, 'Cl purpose', 12, '2025-07-03 08:32:38', 'accepted', '2', '2025-05-03 14:03:17', 'LN202507037759', 51000.00, 2, 12750.00, '123,123,12345(09-07-2025)'),
(10, 'M1002', 'Mohan Ram d', 200000.00, 'Business loan ', 36, '2025-07-11 07:53:30', 'accepted', '2', '2025-07-11 13:24:44', 'LN202507115436', 204000.00, 0, 0.00, NULL),
(11, '8666051627', 'Manoj Kumar', 300000.00, 'Business loan', 36, '2025-07-14 03:34:40', 'accepted', '2', '2025-07-14 09:08:31', 'LN202507145310', 306000.00, 0, 0.00, NULL),
(12, 'M1002', 'Rohith', 100000.00, 'Business', 12, '2025-07-25 02:50:43', 'ACTIVE', '1', '2025-07-25 08:21:54', 'LN202507253197', 101000.00, 1, 8417.00, '1234(05-09-2025)');

-- --------------------------------------------------------

--
-- Table structure for table `members`
--

CREATE TABLE `members` (
  `id` int(11) NOT NULL,
  `member_id` varchar(10) NOT NULL,
  `name` varchar(100) NOT NULL,
  `gender` varchar(10) DEFAULT NULL,
  `dob` varchar(20) DEFAULT NULL,
  `aadhar_no` varchar(20) DEFAULT NULL,
  `pan_no` varchar(20) DEFAULT NULL,
  `address` text DEFAULT NULL,
  `email` varchar(100) DEFAULT NULL,
  `phone_no` varchar(20) DEFAULT NULL,
  `pan_image_path` varchar(255) DEFAULT NULL,
  `aadhar_image_path` varchar(255) DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `role` enum('member','admin') NOT NULL DEFAULT 'member',
  `password` varchar(255) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `members`
--

INSERT INTO `members` (`id`, `member_id`, `name`, `gender`, `dob`, `aadhar_no`, `pan_no`, `address`, `email`, `phone_no`, `pan_image_path`, `aadhar_image_path`, `created_at`, `role`, `password`) VALUES
(1, 'M1002', 'Mohanram', 'Male', '24/09/2003', '123456789012', '53560656106', '123 chennai', 'mhan@gmail.com', '7418372654', 'uploads/pan_685a42c500f43_head rotation.jpeg', 'uploads/aadhar_685a42c501352_head rotation.jpeg', '2025-06-24 06:16:37', 'member', '100'),
(2, '100', 'Mohanram d', 'Male', '24/09/2003', '1234567890', '1234567890', 'Saveetha college', 'Mohan@gmail.com', '7418372654', 'uploads/pan_685a43622e6e7_pan.jpg', 'uploads/aadhar_685a43622e76f_aadhar.jpg', '2025-06-24 06:19:14', 'admin', '100'),
(3, '7371750976', 'Malar d', 'Female', '23/06/2001', '12345676890', '1234567890', '215/2 big street Thandalam chennai', 'Malar@gmail.com', '8973930888', 'uploads/pan_685cc5b6f38e2_pan.jpg', 'uploads/aadhar_685cc5b6f3b8a_aadhar.jpg', '2025-06-26 03:59:51', 'member', ''),
(4, '2317644301', 'Logeshwari T', 'Female', '25/09/2003', '1234567890123', '123456789', '211 small street chennai', 'Lokeshwari@gmail.com', '7418372655', 'uploads/pan_685cc67805989_pan.jpg', 'uploads/aadhar_685cc67805ccf_aadhar.jpg', '2025-06-26 04:03:04', 'member', ''),
(5, '3942199916', 'Kannagi k', 'Female', '01/01/2001', '1234567890123', '123456789', '200/1 pillayar street chennai', 'Kannagi@gmail.com', '9360321123', 'uploads/pan_685cc6fa57aec_pan.jpg', 'uploads/aadhar_685cc6fa57db4_aadhar.jpg', '2025-06-26 04:05:14', 'member', ''),
(6, '8388081789', 'Rohini s', 'Female', '17/05/2002', '1234567890123', '123456789', '169/a kosa street chennai', 'Rohini@gmail.com', '8682009611', 'uploads/pan_685cc7609e908_pan.jpg', 'uploads/aadhar_685cc7609ecac_aadhar.jpg', '2025-06-26 04:06:56', 'member', ''),
(7, '0054007541', 'Male D', 'Female', '24/09/2003', '123456789012', '123456789', 'Big street chennai', 'Malar@gmail.com', '7418372655', 'uploads/pan_686216840570e_pan.jpg', 'uploads/aadhar_68621684059c9_aadhar.jpg', '2025-06-30 04:45:56', 'member', ''),
(8, '0742902416', '123', '123', '123123', '12312312', '123321312', '123123213213', '123123', '213123123', 'uploads/pan_6864c8856eab0_pan.jpg', 'uploads/aadhar_6864c8856ef75_aadhar.jpg', '2025-07-02 05:49:57', 'member', ''),
(9, '8666051627', 'Manoj Kumar ', 'Male', '24/09/2003', '1234567890', '1234567890', 'Chennai', 'Manoj@gmail.com', '7418372654', 'uploads/pan_687475f8e19cf_pan.jpg', 'uploads/aadhar_687475f8e1bdb_aadhar.jpg', '2025-07-14 03:14:00', 'member', ''),
(10, '0304299403', 'Doctor Prasanth', 'Male', '23/03/203', '1234567890', '123456778', 'Chennmai', 'Prasath@gmail.com', '1234567890', 'uploads/pan_68748dce6d56a_pan.jpg', 'uploads/aadhar_68748dce6d878_aadhar.jpg', '2025-07-14 04:55:42', 'member', ''),
(12, 'M2041', 'Maina', 'Female', '22.7.2025', '17065856', '6642774773', 'Nedupuli', 'Mohan@gmail.com', '5796846879', 'uploads/pan_68807b0523cc1_pan.jpg', 'uploads/aadhar_68807b0523f70_aadhar.jpg', '2025-07-23 06:02:45', 'member', 'TrEH9yQt');

--
-- Indexes for dumped tables
--

--
-- Indexes for table `feedbacks`
--
ALTER TABLE `feedbacks`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `loan_applications`
--
ALTER TABLE `loan_applications`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `members`
--
ALTER TABLE `members`
  ADD PRIMARY KEY (`id`);

--
-- AUTO_INCREMENT for dumped tables
--

--
-- AUTO_INCREMENT for table `feedbacks`
--
ALTER TABLE `feedbacks`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=5;

--
-- AUTO_INCREMENT for table `loan_applications`
--
ALTER TABLE `loan_applications`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=13;

--
-- AUTO_INCREMENT for table `members`
--
ALTER TABLE `members`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=13;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
