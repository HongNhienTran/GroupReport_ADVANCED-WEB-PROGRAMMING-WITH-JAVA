-- =============================================================================
-- THE SWEET LAB - COMPLETE DATABASE INIT SCRIPT (MariaDB)
-- Tạo mới toàn bộ cấu trúc bảng (Schema) và dữ liệu mẫu ban đầu (Seed Data).
-- Chỉ cần chạy duy nhất file này trên MariaDB.
-- Mật khẩu mặc định cho 5 tài khoản mẫu (BCrypt): SweetLab@2026
-- =============================================================================

CREATE DATABASE IF NOT EXISTS the_sweet_lab CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE the_sweet_lab;
SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS = 0;
/*M!999999\- enable the sandbox mode */ 
-- MariaDB dump 10.20-12.3.3-MariaDB, for Win64 (AMD64)
--
-- Host: localhost    Database: the_sweet_lab
-- ------------------------------------------------------
-- Server version	12.3.3-MariaDB

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*M!100616 SET @OLD_NOTE_VERBOSITY=@@NOTE_VERBOSITY, NOTE_VERBOSITY=0 */;

--
-- Table structure for table `accounts`
--

DROP TABLE IF EXISTS `accounts`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `accounts` (
  `id` bigint(20) NOT NULL AUTO_INCREMENT,
  `created_at` datetime(6) NOT NULL,
  `email` varchar(255) NOT NULL,
  `last_login_at` datetime(6) DEFAULT NULL,
  `password_hash` varchar(255) NOT NULL,
  `phone` varchar(255) DEFAULT NULL,
  `role` enum('ADMIN','CUSTOMER') NOT NULL,
  `status` enum('ACTIVE','BLOCKED','PENDING_VERIFICATION') NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `UKn7ihswpy07ci568w34q0oi8he` (`email`),
  UNIQUE KEY `UK8rrji25uac5w2w1aslevt39a2` (`phone`)
) ENGINE=InnoDB AUTO_INCREMENT=10 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `accounts`
--

SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
LOCK TABLES `accounts` WRITE;
/*!40000 ALTER TABLE `accounts` DISABLE KEYS */;
INSERT INTO `accounts` VALUES
(1,'2026-12-03 06:58:47.000000','admin@thesweetlab.vn','2026-12-03 06:58:47.270662','$2a$10$LyFHAmP81ipdvaUVQ.VvJuWA/hYmSnqfOCyQ6NlVVjD2wR8xnA0Gq','0901000001','ADMIN','ACTIVE'),
(2,'2026-12-03 06:58:47.000000','minhanh.nguyen@gmail.com','2026-12-03 06:58:47.373646','$2a$10$LyFHAmP81ipdvaUVQ.VvJuWA/hYmSnqfOCyQ6NlVVjD2wR8xnA0Gq','0902000002','CUSTOMER','ACTIVE'),
(3,'2026-12-03 06:58:47.000000','hoangnam.tran@gmail.com','2026-12-03 06:58:47.461492','$2a$10$LyFHAmP81ipdvaUVQ.VvJuWA/hYmSnqfOCyQ6NlVVjD2wR8xnA0Gq','0903000003','CUSTOMER','ACTIVE'),
(4,'2026-12-03 06:58:47.000000','thuhien.le@gmail.com','2026-12-03 06:58:47.542486','$2a$10$LyFHAmP81ipdvaUVQ.VvJuWA/hYmSnqfOCyQ6NlVVjD2wR8xnA0Gq','0904000004','CUSTOMER','ACTIVE'),
(5,'2026-12-03 06:58:47.000000','quocbao.pham@gmail.com','2026-12-03 06:58:47.628471','$2a$10$LyFHAmP81ipdvaUVQ.VvJuWA/hYmSnqfOCyQ6NlVVjD2wR8xnA0Gq','0905000005','CUSTOMER','ACTIVE');
/*!40000 ALTER TABLE `accounts` ENABLE KEYS */;
UNLOCK TABLES;
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;

--
-- Table structure for table `ai_chat_messages`
--

DROP TABLE IF EXISTS `ai_chat_messages`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `ai_chat_messages` (
  `id` bigint(20) NOT NULL AUTO_INCREMENT,
  `content` text NOT NULL,
  `created_at` datetime(6) NOT NULL,
  `sender_type` enum('ASSISTANT','SYSTEM','USER') NOT NULL,
  `session_id` bigint(20) NOT NULL,
  PRIMARY KEY (`id`),
  KEY `FKncfaarj6gwd37j1fi98bmpmcl` (`session_id`),
  CONSTRAINT `FKncfaarj6gwd37j1fi98bmpmcl` FOREIGN KEY (`session_id`) REFERENCES `ai_chat_sessions` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `ai_chat_messages`
--

SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
LOCK TABLES `ai_chat_messages` WRITE;
/*!40000 ALTER TABLE `ai_chat_messages` DISABLE KEYS */;
/*!40000 ALTER TABLE `ai_chat_messages` ENABLE KEYS */;
UNLOCK TABLES;
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;

--
-- Table structure for table `ai_chat_sessions`
--

DROP TABLE IF EXISTS `ai_chat_sessions`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `ai_chat_sessions` (
  `id` bigint(20) NOT NULL AUTO_INCREMENT,
  `last_message_at` datetime(6) DEFAULT NULL,
  `started_at` datetime(6) NOT NULL,
  `status` enum('ACTIVE','CLOSED') NOT NULL,
  `user_id` bigint(20) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `FK6mxk23rx514hrkne46l8bblp4` (`user_id`),
  CONSTRAINT `FK6mxk23rx514hrkne46l8bblp4` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `ai_chat_sessions`
--

SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
LOCK TABLES `ai_chat_sessions` WRITE;
/*!40000 ALTER TABLE `ai_chat_sessions` DISABLE KEYS */;
/*!40000 ALTER TABLE `ai_chat_sessions` ENABLE KEYS */;
UNLOCK TABLES;
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;

--
-- Table structure for table `auth_tokens`
--

DROP TABLE IF EXISTS `auth_tokens`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `auth_tokens` (
  `id` bigint(20) NOT NULL AUTO_INCREMENT,
  `expired_at` datetime(6) NOT NULL,
  `is_used` bit(1) NOT NULL,
  `token_value` varchar(255) NOT NULL,
  `type` enum('EMAIL_VERIFICATION','OTP','PASSWORD_RESET','REFRESH_TOKEN') NOT NULL,
  `account_id` bigint(20) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `UK8kpfhcukdlhlva4ltr63pw74u` (`token_value`),
  KEY `FKoxqalu1rhvcu7nad7x91gj549` (`account_id`),
  CONSTRAINT `FKoxqalu1rhvcu7nad7x91gj549` FOREIGN KEY (`account_id`) REFERENCES `accounts` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=23 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `auth_tokens`
--

SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
LOCK TABLES `auth_tokens` WRITE;
/*!40000 ALTER TABLE `auth_tokens` DISABLE KEYS */;
INSERT INTO `auth_tokens` VALUES
(18,'2026-12-10 06:58:47.271672',0x00,'a3d51feb-0a94-42a7-b9d6-11086a6caf5e','REFRESH_TOKEN',1),
(19,'2026-12-10 06:58:47.374681',0x00,'795246ea-9316-48b3-a023-ced918fb7d72','REFRESH_TOKEN',2),
(20,'2026-12-10 06:58:47.463474',0x00,'2d2cac1b-aa75-47f3-bd5c-2549f8469443','REFRESH_TOKEN',3),
(21,'2026-12-10 06:58:47.544472',0x00,'94230473-4e80-42b9-a2fe-ba0c25c2ba99','REFRESH_TOKEN',4),
(22,'2026-12-10 06:58:47.631488',0x00,'ac7b90ae-6747-429e-bc41-5105bebf185b','REFRESH_TOKEN',5);
/*!40000 ALTER TABLE `auth_tokens` ENABLE KEYS */;
UNLOCK TABLES;
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;

--
-- Table structure for table `brands`
--

DROP TABLE IF EXISTS `brands`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `brands` (
  `id` bigint(20) NOT NULL AUTO_INCREMENT,
  `country` varchar(255) DEFAULT NULL,
  `logo_url` varchar(255) DEFAULT NULL,
  `name` varchar(255) NOT NULL,
  `slug` varchar(255) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `UKpnhnc9urm6fro7oseu9vka70q` (`slug`)
) ENGINE=InnoDB AUTO_INCREMENT=9 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `brands`
--

SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
LOCK TABLES `brands` WRITE;
/*!40000 ALTER TABLE `brands` DISABLE KEYS */;
INSERT INTO `brands` VALUES
(1,'Việt Nam','/brands/the-sweet-lab.jpg','The Sweet Lab Signature','the-sweet-lab'),
(2,'Việt Nam','/brands/cacaovita.jpg','Cacaovita','cacaovita'),
(3,'Việt Nam','/brands/nutribloom.jpg','NutriBloom','nutribloom'),
(4,'Việt Nam','/brands/berryzen.jpg','BerryZen','berryzen'),
(5,'Việt Nam','/brands/ketoflora.jpg','KetoFlora','ketoflora'),
(6,'Việt Nam','/brands/purechoc-artisans.jpg','PureChoc Artisans','purechoc-artisans'),
(7,'Việt Nam','/brands/sweetie-present.jpg','Sweetie Present','sweetie-present'),
(8,'Việt Nam','/brands/aurabake.jpg','AuraBake Clean Treats','aurabake');
/*!40000 ALTER TABLE `brands` ENABLE KEYS */;
UNLOCK TABLES;
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;

--
-- Table structure for table `cart_items`
--

DROP TABLE IF EXISTS `cart_items`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `cart_items` (
  `quantity` int(11) NOT NULL,
  `cart_id` bigint(20) NOT NULL,
  `product_variant_id` bigint(20) NOT NULL,
  PRIMARY KEY (`cart_id`,`product_variant_id`),
  KEY `FKn1s4l7h0vm4o259wpu7ft0y2y` (`product_variant_id`),
  CONSTRAINT `FKn1s4l7h0vm4o259wpu7ft0y2y` FOREIGN KEY (`product_variant_id`) REFERENCES `product_variants` (`id`),
  CONSTRAINT `FKpcttvuq4mxppo8sxggjtn5i2c` FOREIGN KEY (`cart_id`) REFERENCES `carts` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `cart_items`
--

SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
LOCK TABLES `cart_items` WRITE;
/*!40000 ALTER TABLE `cart_items` DISABLE KEYS */;
/*!40000 ALTER TABLE `cart_items` ENABLE KEYS */;
UNLOCK TABLES;
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;

--
-- Table structure for table `carts`
--

DROP TABLE IF EXISTS `carts`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `carts` (
  `id` bigint(20) NOT NULL AUTO_INCREMENT,
  `user_id` bigint(20) DEFAULT NULL,
  `guest_session_id` varchar(100) DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `UK64t7ox312pqal3p7fg9o503c2` (`user_id`),
  UNIQUE KEY `UKrootxuwugfxxs9m5oiq9e4q64` (`guest_session_id`),
  CONSTRAINT `FKb5o626f86h46m4s7ms6ginnop` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=10 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `carts`
--

SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
LOCK TABLES `carts` WRITE;
/*!40000 ALTER TABLE `carts` DISABLE KEYS */;
INSERT INTO `carts` VALUES
(2,2,NULL),
(3,3,NULL),
(4,4,NULL),
(5,5,NULL);
/*!40000 ALTER TABLE `carts` ENABLE KEYS */;
UNLOCK TABLES;
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;

--
-- Table structure for table `categories`
--

DROP TABLE IF EXISTS `categories`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `categories` (
  `id` bigint(20) NOT NULL AUTO_INCREMENT,
  `description` text DEFAULT NULL,
  `name` varchar(255) NOT NULL,
  `slug` varchar(255) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `UKoul14ho7bctbefv8jywp5v3i2` (`slug`)
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `categories`
--

SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
LOCK TABLES `categories` WRITE;
/*!40000 ALTER TABLE `categories` DISABLE KEYS */;
INSERT INTO `categories` VALUES
(1,'Các dòng socola đen nguyên chất, socola tươi Nama thuần chay và socola không đường tinh luyện.','Socola','socola'),
(2,'Bánh quy ngũ cốc nguyên cám, bánh ngói hạnh nhân, Biscotti và bánh nướng Keto Low-carb.','Bánh Quy & Bánh Nướng','banh-quy-banh-nuong'),
(3,'Kẹo dẻo hữu cơ thuần chay chiết xuất từ nước ép trái cây tự nhiên, giàu vitamin và chất xơ.','Kẹo Dẻo','keo-deo'),
(4,'Hộp quà tặng cao cấp và combo bánh kẹo dinh dưỡng thiết kế tinh tế cho mọi dịp lễ.','Hộp Quà & Combo Sức Khỏe','hop-qua-combo-suc-khoe');
/*!40000 ALTER TABLE `categories` ENABLE KEYS */;
UNLOCK TABLES;
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;

--
-- Table structure for table `flash_sale_items`
--

DROP TABLE IF EXISTS `flash_sale_items`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `flash_sale_items` (
  `display_order` int(11) NOT NULL,
  `flash_sale_price` decimal(15,2) NOT NULL,
  `quantity_limit` int(11) NOT NULL,
  `sold_quantity` int(11) NOT NULL,
  `flash_sale_id` bigint(20) NOT NULL,
  `product_variant_id` bigint(20) NOT NULL,
  PRIMARY KEY (`flash_sale_id`,`product_variant_id`),
  KEY `FK5sli396sgnmthyn2y7cih57fn` (`product_variant_id`),
  CONSTRAINT `FK5sli396sgnmthyn2y7cih57fn` FOREIGN KEY (`product_variant_id`) REFERENCES `product_variants` (`id`),
  CONSTRAINT `FKmr5agn0eu29xqqog30yspa3e3` FOREIGN KEY (`flash_sale_id`) REFERENCES `flash_sales` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `flash_sale_items`
--

SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
LOCK TABLES `flash_sale_items` WRITE;
/*!40000 ALTER TABLE `flash_sale_items` DISABLE KEYS */;
INSERT INTO `flash_sale_items` VALUES
(2,161000.00,10,0,1,125),
(1,123000.00,10,0,1,129),
(0,330000.00,10,0,1,133),
(2,201000.00,10,0,2,116),
(1,605000.00,10,0,2,119),
(0,269000.00,10,0,2,122),
(2,384000.00,10,0,3,110),
(1,272000.00,10,0,3,112),
(0,440000.00,10,0,3,114);
/*!40000 ALTER TABLE `flash_sale_items` ENABLE KEYS */;
UNLOCK TABLES;
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;

--
-- Table structure for table `flash_sales`
--

DROP TABLE IF EXISTS `flash_sales`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `flash_sales` (
  `id` bigint(20) NOT NULL AUTO_INCREMENT,
  `end_time` datetime(6) NOT NULL,
  `start_time` datetime(6) NOT NULL,
  `status` enum('ACTIVE','CANCELLED','ENDED','UPCOMING') NOT NULL,
  `title` varchar(255) NOT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `flash_sales`
--

SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
LOCK TABLES `flash_sales` WRITE;
/*!40000 ALTER TABLE `flash_sales` DISABLE KEYS */;
INSERT INTO `flash_sales` VALUES
(1,'2026-12-03 13:30:00.000000','2026-12-03 12:30:00.000000','UPCOMING','Flash Sale Trưa Lành Mạnh (12h30 - 13h30)'),
(2,'2026-12-03 15:00:00.000000','2026-12-03 13:35:00.000000','UPCOMING','Flash Sale Đầu Chiều (13h35 - 15h00)'),
(3,'2026-12-03 16:30:00.000000','2026-12-03 15:00:00.000000','UPCOMING','Flash Sale Trà Chiều (15h00 - 16h30)');
/*!40000 ALTER TABLE `flash_sales` ENABLE KEYS */;
UNLOCK TABLES;
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;

--
-- Table structure for table `nutrition_facts`
--

DROP TABLE IF EXISTS `nutrition_facts`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `nutrition_facts` (
  `product_id` bigint(20) NOT NULL,
  `calories` double NOT NULL,
  `carb_g` double DEFAULT NULL,
  `fat_g` double DEFAULT NULL,
  `fiber_g` double DEFAULT NULL,
  `per_amount_g` double NOT NULL,
  `protein_g` double DEFAULT NULL,
  `sodium_mg` double DEFAULT NULL,
  `sugar_g` double DEFAULT NULL,
  PRIMARY KEY (`product_id`),
  CONSTRAINT `FK60dxwu1kp91prwq59g2x63v77` FOREIGN KEY (`product_id`) REFERENCES `products` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `nutrition_facts`
--

SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
LOCK TABLES `nutrition_facts` WRITE;
/*!40000 ALTER TABLE `nutrition_facts` DISABLE KEYS */;
INSERT INTO `nutrition_facts` VALUES
(1,540,42,36,11,100,8.2,15,22),
(2,560,28,44,14,100,10.5,12,11),
(3,585,16,50,16,100,12,10,1.5),
(4,490,34,35,6.5,100,5.5,25,18),
(5,470,28,34,5,100,6,20,4),
(6,530,30,40,7.2,100,7.8,22,14),
(7,550,32,41,9,100,11.2,18,16),
(8,510,18,43,15,100,9,14,1),
(9,535,40,36,10.5,100,8,180,20),
(10,520,38,35,12,100,9.5,20,17),
(11,485,32,35,6,100,5.8,24,15),
(12,545,39,38,5.5,100,8.6,30,19),
(13,460,24,28,8,100,22,140,3.5),
(14,530,39,36,10,100,8.4,16,18),
(15,560,29,44,8.5,100,9.2,22,14),
(16,495,22,37,7.5,100,16.5,95,4.5),
(17,415,48,18,8.5,100,13,110,9),
(18,420,47,19,8,100,12.5,105,8.5),
(19,440,52,20,9.5,100,10.5,130,12),
(20,465,11,40,6,100,15,160,1.5),
(21,430,9.5,38,3.5,100,12.5,145,1.8),
(22,450,46,22,8.8,100,13.5,85,11),
(23,435,26,24,6.5,100,24,190,2.5),
(24,290,38,10.5,5.5,100,9.5,120,8),
(25,510,15,45,14,100,7.5,75,2),
(26,340,36,16,10,100,11,90,9),
(27,430,49,20,10.5,100,11.5,115,5),
(28,490,12,41,13,100,18,320,1.2),
(29,405,58,14,7.5,100,8.5,100,12),
(30,485,20,36,7,100,17.5,90,3),
(31,280,68,0.2,4,100,0.5,15,24),
(32,275,66,0.2,4.5,100,0.5,12,22),
(33,165,38,0.1,18,100,0.4,10,1.5),
(34,270,65,0.1,3.8,100,0.4,14,23),
(35,285,66,1,6,100,1.2,12,24),
(36,175,40,0.2,14,100,0.6,22,4),
(37,290,70,0.1,2.5,100,0.3,10,28),
(38,150,32,0.1,22,100,0.2,12,0.5),
(39,265,63,0.2,4,100,1,18,21),
(40,278,67,0.2,3.5,100,0.5,14,23),
(41,260,62,0.3,4.2,100,0.4,16,20),
(42,275,66,0.2,4.5,100,0.5,15,22),
(43,268,64,0.1,3.8,100,0.4,14,21),
(44,180,42,0.1,12,100,0.4,12,3),
(45,295,60,5.5,3,100,0.8,20,20),
(46,480,42,30,8.5,100,7.5,25,18),
(47,435,40,24,8.5,100,14,100,8),
(48,500,15,43,14,100,11.5,130,1.5),
(49,440,48,22,8,100,8.5,60,16),
(50,410,46,21,7,100,5.5,35,17),
(51,445,30,25,8,100,20,145,5),
(52,550,31,41.5,12.8,100,9.8,55,13),
(53,350,35,19,11,100,8,50,4),
(54,510,31,38,6.8,100,7,22,13),
(55,277,66,0.3,4.5,100,0.6,14,23),
(56,490,32,34,9,100,11,65,10),
(57,390,23,29,15,100,5.6,35,1.5),
(58,340,52,10.5,6.5,100,7,85,14),
(59,178,41,0.2,13,100,0.5,17,3.5),
(60,430,44,23,8.5,100,10.5,75,13);
/*!40000 ALTER TABLE `nutrition_facts` ENABLE KEYS */;
UNLOCK TABLES;
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;

--
-- Table structure for table `nutrition_profile_allergens`
--

DROP TABLE IF EXISTS `nutrition_profile_allergens`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `nutrition_profile_allergens` (
  `nutrition_profile_id` bigint(20) NOT NULL,
  `allergen` enum('EGG','GLUTEN','MILK','PEANUT','SESAME','SOY','SULFITE','TREE_NUT') NOT NULL,
  PRIMARY KEY (`nutrition_profile_id`,`allergen`),
  CONSTRAINT `FKcvwflxbciql753dy90595xsrf` FOREIGN KEY (`nutrition_profile_id`) REFERENCES `nutrition_profiles` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `nutrition_profile_allergens`
--

SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
LOCK TABLES `nutrition_profile_allergens` WRITE;
/*!40000 ALTER TABLE `nutrition_profile_allergens` DISABLE KEYS */;
INSERT INTO `nutrition_profile_allergens` VALUES
(1,'PEANUT'),
(3,'GLUTEN'),
(3,'MILK');
/*!40000 ALTER TABLE `nutrition_profile_allergens` ENABLE KEYS */;
UNLOCK TABLES;
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;

--
-- Table structure for table `nutrition_profiles`
--

DROP TABLE IF EXISTS `nutrition_profiles`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `nutrition_profiles` (
  `id` bigint(20) NOT NULL AUTO_INCREMENT,
  `activity_level` enum('EXTRA_ACTIVE','LIGHT','MODERATE','SEDENTARY','VERY_ACTIVE') NOT NULL,
  `height_cm` double NOT NULL,
  `weight_kg` double NOT NULL,
  `user_id` bigint(20) DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `UK8joo8l6qa0ly9huddx3jkp254` (`user_id`),
  CONSTRAINT `FK1dydq5mj4loaovuejgugaqcdx` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `nutrition_profiles`
--

SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
LOCK TABLES `nutrition_profiles` WRITE;
/*!40000 ALTER TABLE `nutrition_profiles` DISABLE KEYS */;
INSERT INTO `nutrition_profiles` VALUES
(1,'MODERATE',162,52,2),
(2,'VERY_ACTIVE',175,74,3),
(3,'LIGHT',158,48,4),
(4,'MODERATE',172,68,5);
/*!40000 ALTER TABLE `nutrition_profiles` ENABLE KEYS */;
UNLOCK TABLES;
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;

--
-- Table structure for table `nutrition_tags`
--

DROP TABLE IF EXISTS `nutrition_tags`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `nutrition_tags` (
  `id` bigint(20) NOT NULL AUTO_INCREMENT,
  `description` varchar(255) DEFAULT NULL,
  `name` varchar(255) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `UKn9q62w0pn18njpfbsksdoee9s` (`name`)
) ENGINE=InnoDB AUTO_INCREMENT=8 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `nutrition_tags`
--

SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
LOCK TABLES `nutrition_tags` WRITE;
/*!40000 ALTER TABLE `nutrition_tags` DISABLE KEYS */;
INSERT INTO `nutrition_tags` VALUES
(1,'Không đường tinh luyện, sử dụng chất tạo ngọt tự nhiên','Sugar-Free'),
(2,'Ít tinh bột (Low-carb), phù hợp chế độ ăn Keto','Keto'),
(3,'100% thuần chay, không nguyên liệu từ động vật','Vegan'),
(4,'Không chứa gluten, an toàn cho người nhạy cảm bột mì','Gluten-Free'),
(5,'Giàu đạm thực vật hoặc whey hỗ trợ tập luyện','High-Protein'),
(6,'Giàu chất xơ tự nhiên tốt cho tiêu hóa','High-Fiber'),
(7,'Nguyên liệu hữu cơ đạt chuẩn sạch','Organic');
/*!40000 ALTER TABLE `nutrition_tags` ENABLE KEYS */;
UNLOCK TABLES;
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;

--
-- Table structure for table `order_items`
--

DROP TABLE IF EXISTS `order_items`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `order_items` (
  `id` bigint(20) NOT NULL AUTO_INCREMENT,
  `product_name` varchar(255) NOT NULL,
  `quantity` int(11) NOT NULL,
  `unit_price` decimal(15,2) NOT NULL,
  `variant_name` varchar(255) NOT NULL,
  `order_id` bigint(20) NOT NULL,
  `product_variant_id` bigint(20) NOT NULL,
  PRIMARY KEY (`id`),
  KEY `FKbioxgbv59vetrxe0ejfubep1w` (`order_id`),
  KEY `FKltmtlue0wixrg1cf0xo7x0l4d` (`product_variant_id`),
  CONSTRAINT `FKbioxgbv59vetrxe0ejfubep1w` FOREIGN KEY (`order_id`) REFERENCES `orders` (`id`),
  CONSTRAINT `FKltmtlue0wixrg1cf0xo7x0l4d` FOREIGN KEY (`product_variant_id`) REFERENCES `product_variants` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=38 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `order_items`
--

SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
LOCK TABLES `order_items` WRITE;
/*!40000 ALTER TABLE `order_items` DISABLE KEYS */;
INSERT INTO `order_items` VALUES
(8,'Combo Detox & Thanh Lọc Cơ Thể',2,154000.00,'Gói nhỏ 50g',10,129),
(9,'Set Quà Sức Khỏe Mẹ & Bé Yêu',1,201000.00,'Gói nhỏ 50g',11,125),
(10,'Combo Dành Cho Người Tiểu Đường',1,336000.00,'Gói dùng thử 80g',12,122),
(11,'Hộp Quà Doanh Nghiệp Signature VIP',2,756000.00,'Gói dùng thử 80g',13,119),
(12,'Combo Gia Đình – Kẹo Dẻo Trái Cây 4 Vị',1,251000.00,'Gói dùng thử 80g',14,116),
(13,'Hộp Quà Tình Yêu Nama Truffle Box',1,550000.00,'Gói 100g',15,114),
(14,'Combo Văn Phòng Nhẹ Nhàng Không Béo',2,340000.00,'Gói 100g',16,112),
(15,'Hộp Quà Tri Ân – Bộ Tứ Socola Bến Tre',1,480000.00,'Gói 100g',17,110),
(16,'Combo Năng Lượng Gym & Thể Thao',1,360000.00,'Gói 100g',18,108),
(17,'Hộp Quà Thuần Chay Vegan Harmony',2,495000.00,'Tiêu chuẩn (100g)',19,107),
(18,'Giỏ Quà Mây Tre Đan Sweetie Deluxe',1,690000.00,'Tiêu chuẩn (100g)',20,106),
(19,'Set Quà Keto Low-Carb Chuyên Sâu',1,420000.00,'Tiêu chuẩn (100g)',21,105),
(20,'Combo Eat Clean Dáng Khỏe 7 Ngày',2,385000.00,'Tiêu chuẩn (100g)',22,104),
(21,'Hộp Quà An Khang – Socola & Trà Thảo Mộc',1,450000.00,'Tiêu chuẩn (100g)',23,103),
(22,'Kẹo Dẻo Cà Phê Sữa Dừa Thuần Chay',1,47000.00,'Gói nhỏ 50g',24,99),
(23,'Kẹo Dẻo Atiso Đỏ & Hoa Cúc',2,48000.00,'Gói nhỏ 50g',25,95),
(24,'Kẹo Dẻo Đào & Trà Ô Long',1,47000.00,'Gói nhỏ 50g',26,91),
(25,'Kẹo Dẻo Trái Cây Nhiệt Đới Mix',1,68000.00,'Gói dùng thử 80g',27,88),
(26,'Kẹo Dẻo Dứa Thơm & Nghệ Curcumin',2,76000.00,'Gói dùng thử 80g',28,85),
(27,'Kẹo Dẻo Nho Đen & Vitamin B',1,71000.00,'Gói dùng thử 80g',29,82),
(28,'Kẹo Dẻo Lựu Đỏ Collagen Thực Vật',1,95000.00,'Gói 100g',30,80),
(29,'Kẹo Dẻo Keto Chanh Bạc Hà',2,92000.00,'Gói 100g',31,78),
(30,'Kẹo Dẻo Gừng Mật Ong Ấm Cổ',1,78000.00,'Gói 100g',32,76),
(31,'Kẹo Dẻo Táo Xanh & Cần Tây Detox',1,88000.00,'Gói 100g',33,74),
(32,'Kẹo Dẻo Xoài Cát & Hạt Chia',2,82000.00,'Tiêu chuẩn (100g)',34,73),
(33,'Kẹo Dẻo Cam Chanh Dây Vitamin C',1,75000.00,'Tiêu chuẩn (100g)',35,72),
(34,'Kẹo Dẻo Mâm Xôi Đỏ Không Đường',1,89000.00,'Tiêu chuẩn (100g)',36,71),
(35,'Kẹo Dẻo Việt Quất & Chống Oxy Hóa',2,85000.00,'Tiêu chuẩn (100g)',37,70),
(36,'Combo Detox & Thanh Lọc Cơ Thể',1,154000.00,'Gói nhỏ 50g',38,129),
(37,'Set Quà Sức Khỏe Mẹ & Bé Yêu',1,201000.00,'Gói nhỏ 50g',39,125);
/*!40000 ALTER TABLE `order_items` ENABLE KEYS */;
UNLOCK TABLES;
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;

--
-- Table structure for table `orders`
--

DROP TABLE IF EXISTS `orders`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `orders` (
  `id` bigint(20) NOT NULL AUTO_INCREMENT,
  `created_at` datetime(6) NOT NULL,
  `discount_amount` decimal(15,2) NOT NULL,
  `note` text DEFAULT NULL,
  `order_code` varchar(255) NOT NULL,
  `shipping_address` varchar(255) NOT NULL,
  `shipping_fee` decimal(15,2) NOT NULL,
  `shipping_phone` varchar(255) NOT NULL,
  `shipping_recipient_name` varchar(255) NOT NULL,
  `status` enum('CANCELLED','CONFIRMED','DELIVERED','PENDING','RETURNED','SHIPPING') NOT NULL,
  `updated_at` datetime(6) NOT NULL,
  `user_id` bigint(20) DEFAULT NULL,
  `voucher_id` bigint(20) DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `UKdhk2umg8ijjkg4njg6891trit` (`order_code`),
  KEY `FK32ql8ubntj5uh44ph9659tiih` (`user_id`),
  KEY `FKdimvsocblb17f45ikjr6xn1wj` (`voucher_id`),
  CONSTRAINT `FK32ql8ubntj5uh44ph9659tiih` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`),
  CONSTRAINT `FKdimvsocblb17f45ikjr6xn1wj` FOREIGN KEY (`voucher_id`) REFERENCES `vouchers` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=40 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `orders`
--

SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
LOCK TABLES `orders` WRITE;
/*!40000 ALTER TABLE `orders` DISABLE KEYS */;
INSERT INTO `orders` VALUES
(10,'2026-12-03 06:58:48.157170',25000.00,'Giao thành công','TSL-2026-EEEFCC','123 Nguyễn Huệ, Phường Bến Nghé, Quận 1, TP. Hồ Chí Minh',25000.00,'0902000002','Nguyễn Minh Anh','DELIVERED','2026-12-03 06:58:51.598276',2,4),
(11,'2026-12-03 06:58:48.299168',0.00,'Giao thành công','TSL-2026-9DCAB2','456 Lê Lợi, Phường 7, Quận 3, TP. Hồ Chí Minh',25000.00,'0903000003','Trần Hoàng Nam','DELIVERED','2026-12-03 06:58:51.776723',3,NULL),
(12,'2026-12-03 06:58:48.452163',0.00,'Giao thành công','TSL-2026-E8DDB4','78 Trần Phú, Quận Hải Châu, Đà Nẵng',30000.00,'0904000004','Lê Thu Hiền','DELIVERED','2026-12-03 06:58:51.861730',4,NULL),
(13,'2026-12-03 06:58:48.588165',50000.00,'Giao thành công','TSL-2026-D76787','12 Phố Huế, Quận Hoàn Kiếm, Hà Nội',30000.00,'0905000005','Phạm Quốc Bảo','DELIVERED','2026-12-03 06:58:51.969813',5,6),
(14,'2026-12-03 06:58:48.703162',0.00,'Giao thành công','TSL-2026-0ABE0A','123 Nguyễn Huệ, Phường Bến Nghé, Quận 1, TP. Hồ Chí Minh',25000.00,'0902000002','Nguyễn Minh Anh','DELIVERED','2026-12-03 06:58:52.174788',2,NULL),
(15,'2026-12-03 06:58:48.834312',0.00,'Giao thành công','TSL-2026-FA7C6E','456 Lê Lợi, Phường 7, Quận 3, TP. Hồ Chí Minh',25000.00,'0903000003','Trần Hoàng Nam','DELIVERED','2026-12-03 06:58:52.399833',3,NULL),
(16,'2026-12-03 06:58:48.939323',50000.00,'Giao thành công','TSL-2026-E81DD0','78 Trần Phú, Quận Hải Châu, Đà Nẵng',30000.00,'0904000004','Lê Thu Hiền','DELIVERED','2026-12-03 06:58:52.585111',4,6),
(17,'2026-12-03 06:58:49.032308',0.00,'Giao thành công','TSL-2026-4B83B6','12 Phố Huế, Quận Hoàn Kiếm, Hà Nội',30000.00,'0905000005','Phạm Quốc Bảo','DELIVERED','2026-12-03 06:58:52.777568',5,NULL),
(18,'2026-12-03 06:58:49.116321',0.00,'Giao thành công','TSL-2026-6515F1','123 Nguyễn Huệ, Phường Bến Nghé, Quận 1, TP. Hồ Chí Minh',25000.00,'0902000002','Nguyễn Minh Anh','DELIVERED','2026-12-03 06:58:53.003956',2,NULL),
(19,'2026-12-03 06:58:49.209831',50000.00,'Giao thành công','TSL-2026-8B28F6','456 Lê Lợi, Phường 7, Quận 3, TP. Hồ Chí Minh',25000.00,'0903000003','Trần Hoàng Nam','DELIVERED','2026-12-03 06:58:53.255791',3,6),
(20,'2026-12-03 06:58:49.307830',0.00,'Giao thành công','TSL-2026-EAA0D7','78 Trần Phú, Quận Hải Châu, Đà Nẵng',30000.00,'0904000004','Lê Thu Hiền','DELIVERED','2026-12-03 06:58:53.436844',4,NULL),
(21,'2026-12-03 06:58:49.389826',0.00,'Giao thành công','TSL-2026-A10504','12 Phố Huế, Quận Hoàn Kiếm, Hà Nội',30000.00,'0905000005','Phạm Quốc Bảo','DELIVERED','2026-12-03 06:58:53.672300',5,NULL),
(22,'2026-12-03 06:58:49.510819',50000.00,'Giao thành công','TSL-2026-308E0C','123 Nguyễn Huệ, Phường Bến Nghé, Quận 1, TP. Hồ Chí Minh',25000.00,'0902000002','Nguyễn Minh Anh','DELIVERED','2026-12-03 06:58:53.849151',2,6),
(23,'2026-12-03 06:58:49.601813',0.00,'Giao thành công','TSL-2026-D783D8','456 Lê Lợi, Phường 7, Quận 3, TP. Hồ Chí Minh',25000.00,'0903000003','Trần Hoàng Nam','DELIVERED','2026-12-03 06:58:54.064150',3,NULL),
(24,'2026-12-03 06:58:49.669831',0.00,'Giao thành công','TSL-2026-6E68A3','78 Trần Phú, Quận Hải Châu, Đà Nẵng',30000.00,'0904000004','Lê Thu Hiền','DELIVERED','2026-12-03 06:58:54.230655',4,NULL),
(25,'2026-12-03 06:58:49.743447',0.00,'Giao thành công','TSL-2026-84062A','12 Phố Huế, Quận Hoàn Kiếm, Hà Nội',30000.00,'0905000005','Phạm Quốc Bảo','DELIVERED','2026-12-03 06:58:54.411657',5,NULL),
(26,'2026-12-03 06:58:49.827466',0.00,'Đang chuẩn bị hàng','TSL-2026-D6A86E','123 Nguyễn Huệ, Phường Bến Nghé, Quận 1, TP. Hồ Chí Minh',25000.00,'0902000002','Nguyễn Minh Anh','CONFIRMED','2026-12-03 06:58:54.462634',2,NULL),
(27,'2026-12-03 06:58:49.936946',0.00,'Đơn kiểm thử #18 (COD)','TSL-2026-3C478D','456 Lê Lợi, Phường 7, Quận 3, TP. Hồ Chí Minh',25000.00,'0903000003','Trần Hoàng Nam','PENDING','2026-12-03 06:58:49.936946',3,NULL),
(28,'2026-12-03 06:58:50.032957',22800.00,'Đang chuẩn bị hàng','TSL-2026-40E641','78 Trần Phú, Quận Hải Châu, Đà Nẵng',30000.00,'0904000004','Lê Thu Hiền','CONFIRMED','2026-12-03 06:58:54.485643',4,3),
(29,'2026-12-03 06:58:50.113611',0.00,'Đơn kiểm thử #20 (COD)','TSL-2026-C1BF4E','12 Phố Huế, Quận Hoàn Kiếm, Hà Nội',30000.00,'0905000005','Phạm Quốc Bảo','PENDING','2026-12-03 06:58:50.113611',5,NULL),
(30,'2026-12-03 06:58:50.187033',0.00,'Giao thành công','TSL-2026-32EF72','123 Nguyễn Huệ, Phường Bến Nghé, Quận 1, TP. Hồ Chí Minh',25000.00,'0902000002','Nguyễn Minh Anh','DELIVERED','2026-12-03 06:58:54.656643',2,NULL),
(31,'2026-12-03 06:58:50.347663',27600.00,'Giao thành công','TSL-2026-21474B','456 Lê Lợi, Phường 7, Quận 3, TP. Hồ Chí Minh',25000.00,'0903000003','Trần Hoàng Nam','DELIVERED','2026-12-03 06:58:54.840759',3,3),
(32,'2026-12-03 06:58:50.466937',0.00,'Giao thành công','TSL-2026-2B3A4D','78 Trần Phú, Quận Hải Châu, Đà Nẵng',30000.00,'0904000004','Lê Thu Hiền','DELIVERED','2026-12-03 06:58:55.013773',4,NULL),
(33,'2026-12-03 06:58:50.576868',0.00,'Giao thành công','TSL-2026-7E2E6B','12 Phố Huế, Quận Hoàn Kiếm, Hà Nội',30000.00,'0905000005','Phạm Quốc Bảo','DELIVERED','2026-12-03 06:58:55.184618',5,NULL),
(34,'2026-12-03 06:58:50.702759',24600.00,'Giao thành công','TSL-2026-63C51A','123 Nguyễn Huệ, Phường Bến Nghé, Quận 1, TP. Hồ Chí Minh',25000.00,'0902000002','Nguyễn Minh Anh','DELIVERED','2026-12-03 06:58:55.352539',2,3),
(35,'2026-12-03 06:58:50.834504',0.00,'Giao thành công','TSL-2026-D0626A','456 Lê Lợi, Phường 7, Quận 3, TP. Hồ Chí Minh',25000.00,'0903000003','Trần Hoàng Nam','DELIVERED','2026-12-03 06:58:55.499414',3,NULL),
(36,'2026-12-03 06:58:50.936154',0.00,'Giao thành công','TSL-2026-B8BC9B','78 Trần Phú, Quận Hải Châu, Đà Nẵng',30000.00,'0904000004','Lê Thu Hiền','DELIVERED','2026-12-03 06:58:55.650037',4,NULL),
(37,'2026-12-03 06:58:51.105032',25500.00,'Giao thành công','TSL-2026-04DC11','12 Phố Huế, Quận Hoàn Kiếm, Hà Nội',30000.00,'0905000005','Phạm Quốc Bảo','DELIVERED','2026-12-03 06:58:55.796899',5,3),
(38,'2026-12-03 06:58:51.205042',0.00,'Giao thành công','TSL-2026-8D30DA','123 Nguyễn Huệ, Phường Bến Nghé, Quận 1, TP. Hồ Chí Minh',25000.00,'0902000002','Nguyễn Minh Anh','DELIVERED','2026-12-03 06:58:55.942628',2,NULL),
(39,'2026-12-03 06:58:51.306811',0.00,'Đơn kiểm thử #30 (BANKING)','TSL-2026-A77AB2','456 Lê Lợi, Phường 7, Quận 3, TP. Hồ Chí Minh',25000.00,'0903000003','Trần Hoàng Nam','PENDING','2026-12-03 06:58:51.306811',3,NULL);
/*!40000 ALTER TABLE `orders` ENABLE KEYS */;
UNLOCK TABLES;
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;

--
-- Table structure for table `payments`
--

DROP TABLE IF EXISTS `payments`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `payments` (
  `id` bigint(20) NOT NULL AUTO_INCREMENT,
  `amount` decimal(15,2) NOT NULL,
  `method` enum('BANKING','COD') NOT NULL,
  `paid_at` datetime(6) DEFAULT NULL,
  `status` enum('FAILED','PENDING','REFUNDED','SUCCESS') NOT NULL,
  `transaction_code` varchar(255) DEFAULT NULL,
  `order_id` bigint(20) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `UK8vo36cen604as7etdfwmyjsxt` (`order_id`),
  UNIQUE KEY `UK8inpv30544qjykcwa6ck7pusy` (`transaction_code`),
  CONSTRAINT `FK81gagumt0r8y3rmudcgpbk42l` FOREIGN KEY (`order_id`) REFERENCES `orders` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=40 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `payments`
--

SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
LOCK TABLES `payments` WRITE;
/*!40000 ALTER TABLE `payments` DISABLE KEYS */;
INSERT INTO `payments` VALUES
(10,308000.00,'COD','2026-12-03 06:58:51.552619','SUCCESS','TXN-TSL-2026-EEEFCC',10),
(11,226000.00,'COD','2026-12-03 06:58:51.739560','SUCCESS','TXN-TSL-2026-9DCAB2',11),
(12,366000.00,'COD','2026-12-03 06:58:51.844357','SUCCESS','TXN-TSL-2026-E8DDB4',12),
(13,1492000.00,'COD','2026-12-03 06:58:51.907624','SUCCESS','TXN-TSL-2026-D76787',13),
(14,276000.00,'COD','2026-12-03 06:58:52.097782','SUCCESS','TXN-TSL-2026-0ABE0A',14),
(15,575000.00,'COD','2026-12-03 06:58:52.306801','SUCCESS','TXN-TSL-2026-FA7C6E',15),
(16,660000.00,'COD','2026-12-03 06:58:52.509464','SUCCESS','TXN-TSL-2026-E81DD0',16),
(17,510000.00,'COD','2026-12-03 06:58:52.712916','SUCCESS','TXN-TSL-2026-4B83B6',17),
(18,385000.00,'COD','2026-12-03 06:58:52.928753','SUCCESS','TXN-TSL-2026-6515F1',18),
(19,965000.00,'COD','2026-12-03 06:58:53.183467','SUCCESS','TXN-TSL-2026-8B28F6',19),
(20,720000.00,'COD','2026-12-03 06:58:53.380968','SUCCESS','TXN-TSL-2026-EAA0D7',20),
(21,450000.00,'COD','2026-12-03 06:58:53.594216','SUCCESS','TXN-TSL-2026-A10504',21),
(22,745000.00,'COD','2026-12-03 06:58:53.788244','SUCCESS','TXN-TSL-2026-308E0C',22),
(23,475000.00,'COD','2026-12-03 06:58:54.006241','SUCCESS','TXN-TSL-2026-D783D8',23),
(24,77000.00,'COD','2026-12-03 06:58:54.180651','SUCCESS','TXN-TSL-2026-6E68A3',24),
(25,126000.00,'COD','2026-12-03 06:58:54.354633','SUCCESS','TXN-TSL-2026-84062A',25),
(26,72000.00,'COD',NULL,'PENDING','TXN-20261203065849-93220E',26),
(27,93000.00,'COD',NULL,'PENDING','TXN-20261203065849-53FA38',27),
(28,159200.00,'COD',NULL,'PENDING','TXN-20261203065850-520878',28),
(29,101000.00,'COD',NULL,'PENDING','TXN-20261203065850-F376E5',29),
(30,120000.00,'BANKING','2026-12-03 06:58:54.604648','SUCCESS','TXN-TSL-2026-32EF72',30),
(31,181400.00,'BANKING','2026-12-03 06:58:54.776761','SUCCESS','TXN-TSL-2026-21474B',31),
(32,108000.00,'BANKING','2026-12-03 06:58:54.960652','SUCCESS','TXN-TSL-2026-2B3A4D',32),
(33,118000.00,'BANKING','2026-12-03 06:58:55.126762','SUCCESS','TXN-TSL-2026-7E2E6B',33),
(34,164400.00,'BANKING','2026-12-03 06:58:55.293509','SUCCESS','TXN-TSL-2026-63C51A',34),
(35,100000.00,'BANKING','2026-12-03 06:58:55.455409','SUCCESS','TXN-TSL-2026-D0626A',35),
(36,119000.00,'BANKING','2026-12-03 06:58:55.601043','SUCCESS','TXN-TSL-2026-B8BC9B',36),
(37,174500.00,'BANKING','2026-12-03 06:58:55.748061','SUCCESS','TXN-TSL-2026-04DC11',37),
(38,179000.00,'BANKING','2026-12-03 06:58:55.893504','SUCCESS','TXN-TSL-2026-8D30DA',38),
(39,226000.00,'BANKING',NULL,'PENDING','TXN-20261203065851-61C650',39);
/*!40000 ALTER TABLE `payments` ENABLE KEYS */;
UNLOCK TABLES;
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;

--
-- Table structure for table `product_allergens`
--

DROP TABLE IF EXISTS `product_allergens`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `product_allergens` (
  `product_id` bigint(20) NOT NULL,
  `allergen` enum('EGG','GLUTEN','MILK','PEANUT','SESAME','SOY','SULFITE','TREE_NUT') NOT NULL,
  PRIMARY KEY (`product_id`,`allergen`),
  CONSTRAINT `FKps3ek2a1xvrk0h8dqaqn29hb1` FOREIGN KEY (`product_id`) REFERENCES `products` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `product_allergens`
--

SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
LOCK TABLES `product_allergens` WRITE;
/*!40000 ALTER TABLE `product_allergens` DISABLE KEYS */;
INSERT INTO `product_allergens` VALUES
(6,'TREE_NUT'),
(7,'TREE_NUT'),
(12,'TREE_NUT'),
(13,'PEANUT'),
(15,'TREE_NUT'),
(16,'EGG'),
(16,'MILK'),
(16,'TREE_NUT'),
(17,'EGG'),
(17,'GLUTEN'),
(17,'TREE_NUT'),
(18,'EGG'),
(18,'GLUTEN'),
(18,'TREE_NUT'),
(19,'GLUTEN'),
(20,'EGG'),
(20,'MILK'),
(20,'TREE_NUT'),
(21,'EGG'),
(21,'MILK'),
(21,'TREE_NUT'),
(22,'GLUTEN'),
(22,'TREE_NUT'),
(23,'MILK'),
(23,'PEANUT'),
(24,'EGG'),
(24,'TREE_NUT'),
(27,'GLUTEN'),
(27,'SESAME'),
(28,'MILK'),
(28,'TREE_NUT'),
(29,'GLUTEN'),
(30,'EGG'),
(30,'TREE_NUT'),
(46,'TREE_NUT'),
(47,'EGG'),
(47,'GLUTEN'),
(47,'TREE_NUT'),
(48,'MILK'),
(48,'TREE_NUT'),
(49,'GLUTEN'),
(49,'TREE_NUT'),
(51,'MILK'),
(51,'PEANUT'),
(51,'TREE_NUT'),
(53,'EGG'),
(53,'TREE_NUT'),
(54,'TREE_NUT'),
(56,'EGG'),
(56,'TREE_NUT'),
(58,'EGG'),
(58,'GLUTEN'),
(60,'EGG'),
(60,'GLUTEN'),
(60,'TREE_NUT');
/*!40000 ALTER TABLE `product_allergens` ENABLE KEYS */;
UNLOCK TABLES;
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;

--
-- Table structure for table `product_images`
--

DROP TABLE IF EXISTS `product_images`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `product_images` (
  `id` bigint(20) NOT NULL AUTO_INCREMENT,
  `display_order` int(11) NOT NULL,
  `image_url` varchar(255) NOT NULL,
  `is_thumbnail` bit(1) NOT NULL,
  `product_id` bigint(20) NOT NULL,
  PRIMARY KEY (`id`),
  KEY `FKqnq71xsohugpqwf3c9gxmsuy` (`product_id`),
  CONSTRAINT `FKqnq71xsohugpqwf3c9gxmsuy` FOREIGN KEY (`product_id`) REFERENCES `products` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=241 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `product_images`
--

SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
LOCK TABLES `product_images` WRITE;
/*!40000 ALTER TABLE `product_images` DISABLE KEYS */;
INSERT INTO `product_images` VALUES
(1,1,'https://res.cloudinary.com/det724qml/image/upload/v1795629727/the-sweet-lab/products/bwffxlszvdr4xeba21rb.jpg',0x01,1),
(2,2,'https://res.cloudinary.com/det724qml/image/upload/v1795629730/the-sweet-lab/products/gxi0ieb8kiayd5oddszd.jpg',0x00,1),
(3,3,'https://res.cloudinary.com/det724qml/image/upload/v1795629756/the-sweet-lab/products/whccporw5kc52ymwlug9.jpg',0x00,1),
(4,4,'https://res.cloudinary.com/det724qml/image/upload/v1795629748/the-sweet-lab/products/vh7g3jgcvmnpe3clpdb6.jpg',0x00,1),
(5,1,'https://res.cloudinary.com/det724qml/image/upload/v1795629727/the-sweet-lab/products/bwffxlszvdr4xeba21rb.jpg',0x01,2),
(6,2,'https://res.cloudinary.com/det724qml/image/upload/v1795629730/the-sweet-lab/products/gxi0ieb8kiayd5oddszd.jpg',0x00,2),
(7,3,'https://res.cloudinary.com/det724qml/image/upload/v1795629756/the-sweet-lab/products/whccporw5kc52ymwlug9.jpg',0x00,2),
(8,4,'https://res.cloudinary.com/det724qml/image/upload/v1795629748/the-sweet-lab/products/vh7g3jgcvmnpe3clpdb6.jpg',0x00,2),
(9,1,'https://res.cloudinary.com/det724qml/image/upload/v1795629727/the-sweet-lab/products/bwffxlszvdr4xeba21rb.jpg',0x01,3),
(10,2,'https://res.cloudinary.com/det724qml/image/upload/v1795629730/the-sweet-lab/products/gxi0ieb8kiayd5oddszd.jpg',0x00,3),
(11,3,'https://res.cloudinary.com/det724qml/image/upload/v1795629756/the-sweet-lab/products/whccporw5kc52ymwlug9.jpg',0x00,3),
(12,4,'https://res.cloudinary.com/det724qml/image/upload/v1795629748/the-sweet-lab/products/vh7g3jgcvmnpe3clpdb6.jpg',0x00,3),
(13,1,'https://res.cloudinary.com/det724qml/image/upload/v1795629730/the-sweet-lab/products/gxi0ieb8kiayd5oddszd.jpg',0x01,4),
(14,2,'https://res.cloudinary.com/det724qml/image/upload/v1795629727/the-sweet-lab/products/bwffxlszvdr4xeba21rb.jpg',0x00,4),
(15,3,'https://res.cloudinary.com/det724qml/image/upload/v1795629748/the-sweet-lab/products/vh7g3jgcvmnpe3clpdb6.jpg',0x00,4),
(16,4,'https://res.cloudinary.com/det724qml/image/upload/v1795629756/the-sweet-lab/products/whccporw5kc52ymwlug9.jpg',0x00,4),
(17,1,'https://res.cloudinary.com/det724qml/image/upload/v1795629730/the-sweet-lab/products/gxi0ieb8kiayd5oddszd.jpg',0x01,5),
(18,2,'https://res.cloudinary.com/det724qml/image/upload/v1795629727/the-sweet-lab/products/bwffxlszvdr4xeba21rb.jpg',0x00,5),
(19,3,'https://res.cloudinary.com/det724qml/image/upload/v1795629748/the-sweet-lab/products/vh7g3jgcvmnpe3clpdb6.jpg',0x00,5),
(20,4,'https://res.cloudinary.com/det724qml/image/upload/v1795629756/the-sweet-lab/products/whccporw5kc52ymwlug9.jpg',0x00,5),
(21,1,'https://res.cloudinary.com/det724qml/image/upload/v1795629730/the-sweet-lab/products/gxi0ieb8kiayd5oddszd.jpg',0x01,6),
(22,2,'https://res.cloudinary.com/det724qml/image/upload/v1795629727/the-sweet-lab/products/bwffxlszvdr4xeba21rb.jpg',0x00,6),
(23,3,'https://res.cloudinary.com/det724qml/image/upload/v1795629748/the-sweet-lab/products/vh7g3jgcvmnpe3clpdb6.jpg',0x00,6),
(24,4,'https://res.cloudinary.com/det724qml/image/upload/v1795629756/the-sweet-lab/products/whccporw5kc52ymwlug9.jpg',0x00,6),
(25,1,'https://res.cloudinary.com/det724qml/image/upload/v1795629730/the-sweet-lab/products/gxi0ieb8kiayd5oddszd.jpg',0x01,7),
(26,2,'https://res.cloudinary.com/det724qml/image/upload/v1795629727/the-sweet-lab/products/bwffxlszvdr4xeba21rb.jpg',0x00,7),
(27,3,'https://res.cloudinary.com/det724qml/image/upload/v1795629748/the-sweet-lab/products/vh7g3jgcvmnpe3clpdb6.jpg',0x00,7),
(28,4,'https://res.cloudinary.com/det724qml/image/upload/v1795629756/the-sweet-lab/products/whccporw5kc52ymwlug9.jpg',0x00,7),
(29,1,'https://res.cloudinary.com/det724qml/image/upload/v1795629727/the-sweet-lab/products/bwffxlszvdr4xeba21rb.jpg',0x01,8),
(30,2,'https://res.cloudinary.com/det724qml/image/upload/v1795629730/the-sweet-lab/products/gxi0ieb8kiayd5oddszd.jpg',0x00,8),
(31,3,'https://res.cloudinary.com/det724qml/image/upload/v1795629756/the-sweet-lab/products/whccporw5kc52ymwlug9.jpg',0x00,8),
(32,4,'https://res.cloudinary.com/det724qml/image/upload/v1795629748/the-sweet-lab/products/vh7g3jgcvmnpe3clpdb6.jpg',0x00,8),
(33,1,'https://res.cloudinary.com/det724qml/image/upload/v1795629727/the-sweet-lab/products/bwffxlszvdr4xeba21rb.jpg',0x01,9),
(34,2,'https://res.cloudinary.com/det724qml/image/upload/v1795629730/the-sweet-lab/products/gxi0ieb8kiayd5oddszd.jpg',0x00,9),
(35,3,'https://res.cloudinary.com/det724qml/image/upload/v1795629756/the-sweet-lab/products/whccporw5kc52ymwlug9.jpg',0x00,9),
(36,4,'https://res.cloudinary.com/det724qml/image/upload/v1795629748/the-sweet-lab/products/vh7g3jgcvmnpe3clpdb6.jpg',0x00,9),
(37,1,'https://res.cloudinary.com/det724qml/image/upload/v1795629730/the-sweet-lab/products/gxi0ieb8kiayd5oddszd.jpg',0x01,10),
(38,2,'https://res.cloudinary.com/det724qml/image/upload/v1795629727/the-sweet-lab/products/bwffxlszvdr4xeba21rb.jpg',0x00,10),
(39,3,'https://res.cloudinary.com/det724qml/image/upload/v1795629748/the-sweet-lab/products/vh7g3jgcvmnpe3clpdb6.jpg',0x00,10),
(40,4,'https://res.cloudinary.com/det724qml/image/upload/v1795629756/the-sweet-lab/products/whccporw5kc52ymwlug9.jpg',0x00,10),
(41,1,'https://res.cloudinary.com/det724qml/image/upload/v1795629730/the-sweet-lab/products/gxi0ieb8kiayd5oddszd.jpg',0x01,11),
(42,2,'https://res.cloudinary.com/det724qml/image/upload/v1795629727/the-sweet-lab/products/bwffxlszvdr4xeba21rb.jpg',0x00,11),
(43,3,'https://res.cloudinary.com/det724qml/image/upload/v1795629748/the-sweet-lab/products/vh7g3jgcvmnpe3clpdb6.jpg',0x00,11),
(44,4,'https://res.cloudinary.com/det724qml/image/upload/v1795629756/the-sweet-lab/products/whccporw5kc52ymwlug9.jpg',0x00,11),
(45,1,'https://res.cloudinary.com/det724qml/image/upload/v1795629730/the-sweet-lab/products/gxi0ieb8kiayd5oddszd.jpg',0x01,12),
(46,2,'https://res.cloudinary.com/det724qml/image/upload/v1795629727/the-sweet-lab/products/bwffxlszvdr4xeba21rb.jpg',0x00,12),
(47,3,'https://res.cloudinary.com/det724qml/image/upload/v1795629748/the-sweet-lab/products/vh7g3jgcvmnpe3clpdb6.jpg',0x00,12),
(48,4,'https://res.cloudinary.com/det724qml/image/upload/v1795629756/the-sweet-lab/products/whccporw5kc52ymwlug9.jpg',0x00,12),
(49,1,'https://res.cloudinary.com/det724qml/image/upload/v1795629727/the-sweet-lab/products/bwffxlszvdr4xeba21rb.jpg',0x01,13),
(50,2,'https://res.cloudinary.com/det724qml/image/upload/v1795629730/the-sweet-lab/products/gxi0ieb8kiayd5oddszd.jpg',0x00,13),
(51,3,'https://res.cloudinary.com/det724qml/image/upload/v1795629756/the-sweet-lab/products/whccporw5kc52ymwlug9.jpg',0x00,13),
(52,4,'https://res.cloudinary.com/det724qml/image/upload/v1795629748/the-sweet-lab/products/vh7g3jgcvmnpe3clpdb6.jpg',0x00,13),
(53,1,'https://res.cloudinary.com/det724qml/image/upload/v1795629727/the-sweet-lab/products/bwffxlszvdr4xeba21rb.jpg',0x01,14),
(54,2,'https://res.cloudinary.com/det724qml/image/upload/v1795629730/the-sweet-lab/products/gxi0ieb8kiayd5oddszd.jpg',0x00,14),
(55,3,'https://res.cloudinary.com/det724qml/image/upload/v1795629756/the-sweet-lab/products/whccporw5kc52ymwlug9.jpg',0x00,14),
(56,4,'https://res.cloudinary.com/det724qml/image/upload/v1795629748/the-sweet-lab/products/vh7g3jgcvmnpe3clpdb6.jpg',0x00,14),
(57,1,'https://res.cloudinary.com/det724qml/image/upload/v1795629730/the-sweet-lab/products/gxi0ieb8kiayd5oddszd.jpg',0x01,15),
(58,2,'https://res.cloudinary.com/det724qml/image/upload/v1795629727/the-sweet-lab/products/bwffxlszvdr4xeba21rb.jpg',0x00,15),
(59,3,'https://res.cloudinary.com/det724qml/image/upload/v1795629748/the-sweet-lab/products/vh7g3jgcvmnpe3clpdb6.jpg',0x00,15),
(60,4,'https://res.cloudinary.com/det724qml/image/upload/v1795629756/the-sweet-lab/products/whccporw5kc52ymwlug9.jpg',0x00,15),
(61,1,'https://res.cloudinary.com/det724qml/image/upload/v1795629738/the-sweet-lab/products/blxoiavmaukubd6unkj6.jpg',0x01,16),
(62,2,'https://res.cloudinary.com/det724qml/image/upload/v1795629735/the-sweet-lab/products/utakz3mxzq05tg4kcq0a.jpg',0x00,16),
(63,3,'https://res.cloudinary.com/det724qml/image/upload/v1795629733/the-sweet-lab/products/ptkjnnoten8hejxcy5qt.jpg',0x00,16),
(64,4,'https://res.cloudinary.com/det724qml/image/upload/v1795629756/the-sweet-lab/products/whccporw5kc52ymwlug9.jpg',0x00,16),
(65,1,'https://res.cloudinary.com/det724qml/image/upload/v1795629738/the-sweet-lab/products/blxoiavmaukubd6unkj6.jpg',0x01,17),
(66,2,'https://res.cloudinary.com/det724qml/image/upload/v1795629735/the-sweet-lab/products/utakz3mxzq05tg4kcq0a.jpg',0x00,17),
(67,3,'https://res.cloudinary.com/det724qml/image/upload/v1795629733/the-sweet-lab/products/ptkjnnoten8hejxcy5qt.jpg',0x00,17),
(68,4,'https://res.cloudinary.com/det724qml/image/upload/v1795629756/the-sweet-lab/products/whccporw5kc52ymwlug9.jpg',0x00,17),
(69,1,'https://res.cloudinary.com/det724qml/image/upload/v1795629738/the-sweet-lab/products/blxoiavmaukubd6unkj6.jpg',0x01,18),
(70,2,'https://res.cloudinary.com/det724qml/image/upload/v1795629735/the-sweet-lab/products/utakz3mxzq05tg4kcq0a.jpg',0x00,18),
(71,3,'https://res.cloudinary.com/det724qml/image/upload/v1795629733/the-sweet-lab/products/ptkjnnoten8hejxcy5qt.jpg',0x00,18),
(72,4,'https://res.cloudinary.com/det724qml/image/upload/v1795629756/the-sweet-lab/products/whccporw5kc52ymwlug9.jpg',0x00,18),
(73,1,'https://res.cloudinary.com/det724qml/image/upload/v1795629733/the-sweet-lab/products/ptkjnnoten8hejxcy5qt.jpg',0x01,19),
(74,2,'https://res.cloudinary.com/det724qml/image/upload/v1795629738/the-sweet-lab/products/blxoiavmaukubd6unkj6.jpg',0x00,19),
(75,3,'https://res.cloudinary.com/det724qml/image/upload/v1795629735/the-sweet-lab/products/utakz3mxzq05tg4kcq0a.jpg',0x00,19),
(76,4,'https://res.cloudinary.com/det724qml/image/upload/v1795629756/the-sweet-lab/products/whccporw5kc52ymwlug9.jpg',0x00,19),
(77,1,'https://res.cloudinary.com/det724qml/image/upload/v1795629735/the-sweet-lab/products/utakz3mxzq05tg4kcq0a.jpg',0x01,20),
(78,2,'https://res.cloudinary.com/det724qml/image/upload/v1795629738/the-sweet-lab/products/blxoiavmaukubd6unkj6.jpg',0x00,20),
(79,3,'https://res.cloudinary.com/det724qml/image/upload/v1795629733/the-sweet-lab/products/ptkjnnoten8hejxcy5qt.jpg',0x00,20),
(80,4,'https://res.cloudinary.com/det724qml/image/upload/v1795629750/the-sweet-lab/products/dheihxcqzmhcptcu6lqc.jpg',0x00,20),
(81,1,'https://res.cloudinary.com/det724qml/image/upload/v1795629735/the-sweet-lab/products/utakz3mxzq05tg4kcq0a.jpg',0x01,21),
(82,2,'https://res.cloudinary.com/det724qml/image/upload/v1795629738/the-sweet-lab/products/blxoiavmaukubd6unkj6.jpg',0x00,21),
(83,3,'https://res.cloudinary.com/det724qml/image/upload/v1795629733/the-sweet-lab/products/ptkjnnoten8hejxcy5qt.jpg',0x00,21),
(84,4,'https://res.cloudinary.com/det724qml/image/upload/v1795629750/the-sweet-lab/products/dheihxcqzmhcptcu6lqc.jpg',0x00,21),
(85,1,'https://res.cloudinary.com/det724qml/image/upload/v1795629738/the-sweet-lab/products/blxoiavmaukubd6unkj6.jpg',0x01,22),
(86,2,'https://res.cloudinary.com/det724qml/image/upload/v1795629735/the-sweet-lab/products/utakz3mxzq05tg4kcq0a.jpg',0x00,22),
(87,3,'https://res.cloudinary.com/det724qml/image/upload/v1795629733/the-sweet-lab/products/ptkjnnoten8hejxcy5qt.jpg',0x00,22),
(88,4,'https://res.cloudinary.com/det724qml/image/upload/v1795629756/the-sweet-lab/products/whccporw5kc52ymwlug9.jpg',0x00,22),
(89,1,'https://res.cloudinary.com/det724qml/image/upload/v1795629733/the-sweet-lab/products/ptkjnnoten8hejxcy5qt.jpg',0x01,23),
(90,2,'https://res.cloudinary.com/det724qml/image/upload/v1795629738/the-sweet-lab/products/blxoiavmaukubd6unkj6.jpg',0x00,23),
(91,3,'https://res.cloudinary.com/det724qml/image/upload/v1795629735/the-sweet-lab/products/utakz3mxzq05tg4kcq0a.jpg',0x00,23),
(92,4,'https://res.cloudinary.com/det724qml/image/upload/v1795629756/the-sweet-lab/products/whccporw5kc52ymwlug9.jpg',0x00,23),
(93,1,'https://res.cloudinary.com/det724qml/image/upload/v1795629733/the-sweet-lab/products/ptkjnnoten8hejxcy5qt.jpg',0x01,24),
(94,2,'https://res.cloudinary.com/det724qml/image/upload/v1795629738/the-sweet-lab/products/blxoiavmaukubd6unkj6.jpg',0x00,24),
(95,3,'https://res.cloudinary.com/det724qml/image/upload/v1795629735/the-sweet-lab/products/utakz3mxzq05tg4kcq0a.jpg',0x00,24),
(96,4,'https://res.cloudinary.com/det724qml/image/upload/v1795629756/the-sweet-lab/products/whccporw5kc52ymwlug9.jpg',0x00,24),
(97,1,'https://res.cloudinary.com/det724qml/image/upload/v1795629735/the-sweet-lab/products/utakz3mxzq05tg4kcq0a.jpg',0x01,25),
(98,2,'https://res.cloudinary.com/det724qml/image/upload/v1795629738/the-sweet-lab/products/blxoiavmaukubd6unkj6.jpg',0x00,25),
(99,3,'https://res.cloudinary.com/det724qml/image/upload/v1795629733/the-sweet-lab/products/ptkjnnoten8hejxcy5qt.jpg',0x00,25),
(100,4,'https://res.cloudinary.com/det724qml/image/upload/v1795629750/the-sweet-lab/products/dheihxcqzmhcptcu6lqc.jpg',0x00,25),
(101,1,'https://res.cloudinary.com/det724qml/image/upload/v1795629733/the-sweet-lab/products/ptkjnnoten8hejxcy5qt.jpg',0x01,26),
(102,2,'https://res.cloudinary.com/det724qml/image/upload/v1795629738/the-sweet-lab/products/blxoiavmaukubd6unkj6.jpg',0x00,26),
(103,3,'https://res.cloudinary.com/det724qml/image/upload/v1795629735/the-sweet-lab/products/utakz3mxzq05tg4kcq0a.jpg',0x00,26),
(104,4,'https://res.cloudinary.com/det724qml/image/upload/v1795629756/the-sweet-lab/products/whccporw5kc52ymwlug9.jpg',0x00,26),
(105,1,'https://res.cloudinary.com/det724qml/image/upload/v1795629738/the-sweet-lab/products/blxoiavmaukubd6unkj6.jpg',0x01,27),
(106,2,'https://res.cloudinary.com/det724qml/image/upload/v1795629735/the-sweet-lab/products/utakz3mxzq05tg4kcq0a.jpg',0x00,27),
(107,3,'https://res.cloudinary.com/det724qml/image/upload/v1795629733/the-sweet-lab/products/ptkjnnoten8hejxcy5qt.jpg',0x00,27),
(108,4,'https://res.cloudinary.com/det724qml/image/upload/v1795629756/the-sweet-lab/products/whccporw5kc52ymwlug9.jpg',0x00,27),
(109,1,'https://res.cloudinary.com/det724qml/image/upload/v1795629735/the-sweet-lab/products/utakz3mxzq05tg4kcq0a.jpg',0x01,28),
(110,2,'https://res.cloudinary.com/det724qml/image/upload/v1795629738/the-sweet-lab/products/blxoiavmaukubd6unkj6.jpg',0x00,28),
(111,3,'https://res.cloudinary.com/det724qml/image/upload/v1795629733/the-sweet-lab/products/ptkjnnoten8hejxcy5qt.jpg',0x00,28),
(112,4,'https://res.cloudinary.com/det724qml/image/upload/v1795629750/the-sweet-lab/products/dheihxcqzmhcptcu6lqc.jpg',0x00,28),
(113,1,'https://res.cloudinary.com/det724qml/image/upload/v1795629733/the-sweet-lab/products/ptkjnnoten8hejxcy5qt.jpg',0x01,29),
(114,2,'https://res.cloudinary.com/det724qml/image/upload/v1795629738/the-sweet-lab/products/blxoiavmaukubd6unkj6.jpg',0x00,29),
(115,3,'https://res.cloudinary.com/det724qml/image/upload/v1795629735/the-sweet-lab/products/utakz3mxzq05tg4kcq0a.jpg',0x00,29),
(116,4,'https://res.cloudinary.com/det724qml/image/upload/v1795629756/the-sweet-lab/products/whccporw5kc52ymwlug9.jpg',0x00,29),
(117,1,'https://res.cloudinary.com/det724qml/image/upload/v1795629733/the-sweet-lab/products/ptkjnnoten8hejxcy5qt.jpg',0x01,30),
(118,2,'https://res.cloudinary.com/det724qml/image/upload/v1795629738/the-sweet-lab/products/blxoiavmaukubd6unkj6.jpg',0x00,30),
(119,3,'https://res.cloudinary.com/det724qml/image/upload/v1795629735/the-sweet-lab/products/utakz3mxzq05tg4kcq0a.jpg',0x00,30),
(120,4,'https://res.cloudinary.com/det724qml/image/upload/v1795629756/the-sweet-lab/products/whccporw5kc52ymwlug9.jpg',0x00,30),
(121,1,'https://res.cloudinary.com/det724qml/image/upload/v1795629740/the-sweet-lab/products/xolbxwjwhgsixekcght5.jpg',0x01,31),
(122,2,'https://res.cloudinary.com/det724qml/image/upload/v1795629743/the-sweet-lab/products/qs9s0jkoqsw7aihzxemm.jpg',0x00,31),
(123,3,'https://res.cloudinary.com/det724qml/image/upload/v1795629745/the-sweet-lab/products/gmu0slosnhervfy1ihcx.jpg',0x00,31),
(124,4,'https://res.cloudinary.com/det724qml/image/upload/v1795629750/the-sweet-lab/products/dheihxcqzmhcptcu6lqc.jpg',0x00,31),
(125,1,'https://res.cloudinary.com/det724qml/image/upload/v1795629740/the-sweet-lab/products/xolbxwjwhgsixekcght5.jpg',0x01,32),
(126,2,'https://res.cloudinary.com/det724qml/image/upload/v1795629743/the-sweet-lab/products/qs9s0jkoqsw7aihzxemm.jpg',0x00,32),
(127,3,'https://res.cloudinary.com/det724qml/image/upload/v1795629745/the-sweet-lab/products/gmu0slosnhervfy1ihcx.jpg',0x00,32),
(128,4,'https://res.cloudinary.com/det724qml/image/upload/v1795629750/the-sweet-lab/products/dheihxcqzmhcptcu6lqc.jpg',0x00,32),
(129,1,'https://res.cloudinary.com/det724qml/image/upload/v1795629740/the-sweet-lab/products/xolbxwjwhgsixekcght5.jpg',0x01,33),
(130,2,'https://res.cloudinary.com/det724qml/image/upload/v1795629743/the-sweet-lab/products/qs9s0jkoqsw7aihzxemm.jpg',0x00,33),
(131,3,'https://res.cloudinary.com/det724qml/image/upload/v1795629745/the-sweet-lab/products/gmu0slosnhervfy1ihcx.jpg',0x00,33),
(132,4,'https://res.cloudinary.com/det724qml/image/upload/v1795629750/the-sweet-lab/products/dheihxcqzmhcptcu6lqc.jpg',0x00,33),
(133,1,'https://res.cloudinary.com/det724qml/image/upload/v1795629743/the-sweet-lab/products/qs9s0jkoqsw7aihzxemm.jpg',0x01,34),
(134,2,'https://res.cloudinary.com/det724qml/image/upload/v1795629740/the-sweet-lab/products/xolbxwjwhgsixekcght5.jpg',0x00,34),
(135,3,'https://res.cloudinary.com/det724qml/image/upload/v1795629745/the-sweet-lab/products/gmu0slosnhervfy1ihcx.jpg',0x00,34),
(136,4,'https://res.cloudinary.com/det724qml/image/upload/v1795629753/the-sweet-lab/products/fxvzlw6akep4ztpv5dh4.jpg',0x00,34),
(137,1,'https://res.cloudinary.com/det724qml/image/upload/v1795629743/the-sweet-lab/products/qs9s0jkoqsw7aihzxemm.jpg',0x01,35),
(138,2,'https://res.cloudinary.com/det724qml/image/upload/v1795629740/the-sweet-lab/products/xolbxwjwhgsixekcght5.jpg',0x00,35),
(139,3,'https://res.cloudinary.com/det724qml/image/upload/v1795629745/the-sweet-lab/products/gmu0slosnhervfy1ihcx.jpg',0x00,35),
(140,4,'https://res.cloudinary.com/det724qml/image/upload/v1795629753/the-sweet-lab/products/fxvzlw6akep4ztpv5dh4.jpg',0x00,35),
(141,1,'https://res.cloudinary.com/det724qml/image/upload/v1795629745/the-sweet-lab/products/gmu0slosnhervfy1ihcx.jpg',0x01,36),
(142,2,'https://res.cloudinary.com/det724qml/image/upload/v1795629740/the-sweet-lab/products/xolbxwjwhgsixekcght5.jpg',0x00,36),
(143,3,'https://res.cloudinary.com/det724qml/image/upload/v1795629743/the-sweet-lab/products/qs9s0jkoqsw7aihzxemm.jpg',0x00,36),
(144,4,'https://res.cloudinary.com/det724qml/image/upload/v1795629756/the-sweet-lab/products/whccporw5kc52ymwlug9.jpg',0x00,36),
(145,1,'https://res.cloudinary.com/det724qml/image/upload/v1795629745/the-sweet-lab/products/gmu0slosnhervfy1ihcx.jpg',0x01,37),
(146,2,'https://res.cloudinary.com/det724qml/image/upload/v1795629740/the-sweet-lab/products/xolbxwjwhgsixekcght5.jpg',0x00,37),
(147,3,'https://res.cloudinary.com/det724qml/image/upload/v1795629743/the-sweet-lab/products/qs9s0jkoqsw7aihzxemm.jpg',0x00,37),
(148,4,'https://res.cloudinary.com/det724qml/image/upload/v1795629756/the-sweet-lab/products/whccporw5kc52ymwlug9.jpg',0x00,37),
(149,1,'https://res.cloudinary.com/det724qml/image/upload/v1795629740/the-sweet-lab/products/xolbxwjwhgsixekcght5.jpg',0x01,38),
(150,2,'https://res.cloudinary.com/det724qml/image/upload/v1795629743/the-sweet-lab/products/qs9s0jkoqsw7aihzxemm.jpg',0x00,38),
(151,3,'https://res.cloudinary.com/det724qml/image/upload/v1795629745/the-sweet-lab/products/gmu0slosnhervfy1ihcx.jpg',0x00,38),
(152,4,'https://res.cloudinary.com/det724qml/image/upload/v1795629750/the-sweet-lab/products/dheihxcqzmhcptcu6lqc.jpg',0x00,38),
(153,1,'https://res.cloudinary.com/det724qml/image/upload/v1795629740/the-sweet-lab/products/xolbxwjwhgsixekcght5.jpg',0x01,39),
(154,2,'https://res.cloudinary.com/det724qml/image/upload/v1795629743/the-sweet-lab/products/qs9s0jkoqsw7aihzxemm.jpg',0x00,39),
(155,3,'https://res.cloudinary.com/det724qml/image/upload/v1795629745/the-sweet-lab/products/gmu0slosnhervfy1ihcx.jpg',0x00,39),
(156,4,'https://res.cloudinary.com/det724qml/image/upload/v1795629750/the-sweet-lab/products/dheihxcqzmhcptcu6lqc.jpg',0x00,39),
(157,1,'https://res.cloudinary.com/det724qml/image/upload/v1795629740/the-sweet-lab/products/xolbxwjwhgsixekcght5.jpg',0x01,40),
(158,2,'https://res.cloudinary.com/det724qml/image/upload/v1795629743/the-sweet-lab/products/qs9s0jkoqsw7aihzxemm.jpg',0x00,40),
(159,3,'https://res.cloudinary.com/det724qml/image/upload/v1795629745/the-sweet-lab/products/gmu0slosnhervfy1ihcx.jpg',0x00,40),
(160,4,'https://res.cloudinary.com/det724qml/image/upload/v1795629750/the-sweet-lab/products/dheihxcqzmhcptcu6lqc.jpg',0x00,40),
(161,1,'https://res.cloudinary.com/det724qml/image/upload/v1795629745/the-sweet-lab/products/gmu0slosnhervfy1ihcx.jpg',0x01,41),
(162,2,'https://res.cloudinary.com/det724qml/image/upload/v1795629740/the-sweet-lab/products/xolbxwjwhgsixekcght5.jpg',0x00,41),
(163,3,'https://res.cloudinary.com/det724qml/image/upload/v1795629743/the-sweet-lab/products/qs9s0jkoqsw7aihzxemm.jpg',0x00,41),
(164,4,'https://res.cloudinary.com/det724qml/image/upload/v1795629756/the-sweet-lab/products/whccporw5kc52ymwlug9.jpg',0x00,41),
(165,1,'https://res.cloudinary.com/det724qml/image/upload/v1795629743/the-sweet-lab/products/qs9s0jkoqsw7aihzxemm.jpg',0x01,42),
(166,2,'https://res.cloudinary.com/det724qml/image/upload/v1795629740/the-sweet-lab/products/xolbxwjwhgsixekcght5.jpg',0x00,42),
(167,3,'https://res.cloudinary.com/det724qml/image/upload/v1795629745/the-sweet-lab/products/gmu0slosnhervfy1ihcx.jpg',0x00,42),
(168,4,'https://res.cloudinary.com/det724qml/image/upload/v1795629753/the-sweet-lab/products/fxvzlw6akep4ztpv5dh4.jpg',0x00,42),
(169,1,'https://res.cloudinary.com/det724qml/image/upload/v1795629745/the-sweet-lab/products/gmu0slosnhervfy1ihcx.jpg',0x01,43),
(170,2,'https://res.cloudinary.com/det724qml/image/upload/v1795629740/the-sweet-lab/products/xolbxwjwhgsixekcght5.jpg',0x00,43),
(171,3,'https://res.cloudinary.com/det724qml/image/upload/v1795629743/the-sweet-lab/products/qs9s0jkoqsw7aihzxemm.jpg',0x00,43),
(172,4,'https://res.cloudinary.com/det724qml/image/upload/v1795629756/the-sweet-lab/products/whccporw5kc52ymwlug9.jpg',0x00,43),
(173,1,'https://res.cloudinary.com/det724qml/image/upload/v1795629740/the-sweet-lab/products/xolbxwjwhgsixekcght5.jpg',0x01,44),
(174,2,'https://res.cloudinary.com/det724qml/image/upload/v1795629743/the-sweet-lab/products/qs9s0jkoqsw7aihzxemm.jpg',0x00,44),
(175,3,'https://res.cloudinary.com/det724qml/image/upload/v1795629745/the-sweet-lab/products/gmu0slosnhervfy1ihcx.jpg',0x00,44),
(176,4,'https://res.cloudinary.com/det724qml/image/upload/v1795629750/the-sweet-lab/products/dheihxcqzmhcptcu6lqc.jpg',0x00,44),
(177,1,'https://res.cloudinary.com/det724qml/image/upload/v1795629745/the-sweet-lab/products/gmu0slosnhervfy1ihcx.jpg',0x01,45),
(178,2,'https://res.cloudinary.com/det724qml/image/upload/v1795629740/the-sweet-lab/products/xolbxwjwhgsixekcght5.jpg',0x00,45),
(179,3,'https://res.cloudinary.com/det724qml/image/upload/v1795629743/the-sweet-lab/products/qs9s0jkoqsw7aihzxemm.jpg',0x00,45),
(180,4,'https://res.cloudinary.com/det724qml/image/upload/v1795629756/the-sweet-lab/products/whccporw5kc52ymwlug9.jpg',0x00,45),
(181,1,'https://res.cloudinary.com/det724qml/image/upload/v1795629750/the-sweet-lab/products/dheihxcqzmhcptcu6lqc.jpg',0x01,46),
(182,2,'https://res.cloudinary.com/det724qml/image/upload/v1795629748/the-sweet-lab/products/vh7g3jgcvmnpe3clpdb6.jpg',0x00,46),
(183,3,'https://res.cloudinary.com/det724qml/image/upload/v1795629753/the-sweet-lab/products/fxvzlw6akep4ztpv5dh4.jpg',0x00,46),
(184,4,'https://res.cloudinary.com/det724qml/image/upload/v1795629756/the-sweet-lab/products/whccporw5kc52ymwlug9.jpg',0x00,46),
(185,1,'https://res.cloudinary.com/det724qml/image/upload/v1795629756/the-sweet-lab/products/whccporw5kc52ymwlug9.jpg',0x01,47),
(186,2,'https://res.cloudinary.com/det724qml/image/upload/v1795629748/the-sweet-lab/products/vh7g3jgcvmnpe3clpdb6.jpg',0x00,47),
(187,3,'https://res.cloudinary.com/det724qml/image/upload/v1795629753/the-sweet-lab/products/fxvzlw6akep4ztpv5dh4.jpg',0x00,47),
(188,4,'https://res.cloudinary.com/det724qml/image/upload/v1795629750/the-sweet-lab/products/dheihxcqzmhcptcu6lqc.jpg',0x00,47),
(189,1,'https://res.cloudinary.com/det724qml/image/upload/v1795629756/the-sweet-lab/products/whccporw5kc52ymwlug9.jpg',0x01,48),
(190,2,'https://res.cloudinary.com/det724qml/image/upload/v1795629748/the-sweet-lab/products/vh7g3jgcvmnpe3clpdb6.jpg',0x00,48),
(191,3,'https://res.cloudinary.com/det724qml/image/upload/v1795629753/the-sweet-lab/products/fxvzlw6akep4ztpv5dh4.jpg',0x00,48),
(192,4,'https://res.cloudinary.com/det724qml/image/upload/v1795629750/the-sweet-lab/products/dheihxcqzmhcptcu6lqc.jpg',0x00,48),
(193,1,'https://res.cloudinary.com/det724qml/image/upload/v1795629753/the-sweet-lab/products/fxvzlw6akep4ztpv5dh4.jpg',0x01,49),
(194,2,'https://res.cloudinary.com/det724qml/image/upload/v1795629748/the-sweet-lab/products/vh7g3jgcvmnpe3clpdb6.jpg',0x00,49),
(195,3,'https://res.cloudinary.com/det724qml/image/upload/v1795629750/the-sweet-lab/products/dheihxcqzmhcptcu6lqc.jpg',0x00,49),
(196,4,'https://res.cloudinary.com/det724qml/image/upload/v1795629756/the-sweet-lab/products/whccporw5kc52ymwlug9.jpg',0x00,49),
(197,1,'https://res.cloudinary.com/det724qml/image/upload/v1795629750/the-sweet-lab/products/dheihxcqzmhcptcu6lqc.jpg',0x01,50),
(198,2,'https://res.cloudinary.com/det724qml/image/upload/v1795629748/the-sweet-lab/products/vh7g3jgcvmnpe3clpdb6.jpg',0x00,50),
(199,3,'https://res.cloudinary.com/det724qml/image/upload/v1795629753/the-sweet-lab/products/fxvzlw6akep4ztpv5dh4.jpg',0x00,50),
(200,4,'https://res.cloudinary.com/det724qml/image/upload/v1795629756/the-sweet-lab/products/whccporw5kc52ymwlug9.jpg',0x00,50),
(201,1,'https://res.cloudinary.com/det724qml/image/upload/v1795629756/the-sweet-lab/products/whccporw5kc52ymwlug9.jpg',0x01,51),
(202,2,'https://res.cloudinary.com/det724qml/image/upload/v1795629748/the-sweet-lab/products/vh7g3jgcvmnpe3clpdb6.jpg',0x00,51),
(203,3,'https://res.cloudinary.com/det724qml/image/upload/v1795629753/the-sweet-lab/products/fxvzlw6akep4ztpv5dh4.jpg',0x00,51),
(204,4,'https://res.cloudinary.com/det724qml/image/upload/v1795629750/the-sweet-lab/products/dheihxcqzmhcptcu6lqc.jpg',0x00,51),
(205,1,'https://res.cloudinary.com/det724qml/image/upload/v1795629750/the-sweet-lab/products/dheihxcqzmhcptcu6lqc.jpg',0x01,52),
(206,2,'https://res.cloudinary.com/det724qml/image/upload/v1795629748/the-sweet-lab/products/vh7g3jgcvmnpe3clpdb6.jpg',0x00,52),
(207,3,'https://res.cloudinary.com/det724qml/image/upload/v1795629753/the-sweet-lab/products/fxvzlw6akep4ztpv5dh4.jpg',0x00,52),
(208,4,'https://res.cloudinary.com/det724qml/image/upload/v1795629756/the-sweet-lab/products/whccporw5kc52ymwlug9.jpg',0x00,52),
(209,1,'https://res.cloudinary.com/det724qml/image/upload/v1795629756/the-sweet-lab/products/whccporw5kc52ymwlug9.jpg',0x01,53),
(210,2,'https://res.cloudinary.com/det724qml/image/upload/v1795629748/the-sweet-lab/products/vh7g3jgcvmnpe3clpdb6.jpg',0x00,53),
(211,3,'https://res.cloudinary.com/det724qml/image/upload/v1795629753/the-sweet-lab/products/fxvzlw6akep4ztpv5dh4.jpg',0x00,53),
(212,4,'https://res.cloudinary.com/det724qml/image/upload/v1795629750/the-sweet-lab/products/dheihxcqzmhcptcu6lqc.jpg',0x00,53),
(213,1,'https://res.cloudinary.com/det724qml/image/upload/v1795629750/the-sweet-lab/products/dheihxcqzmhcptcu6lqc.jpg',0x01,54),
(214,2,'https://res.cloudinary.com/det724qml/image/upload/v1795629748/the-sweet-lab/products/vh7g3jgcvmnpe3clpdb6.jpg',0x00,54),
(215,3,'https://res.cloudinary.com/det724qml/image/upload/v1795629753/the-sweet-lab/products/fxvzlw6akep4ztpv5dh4.jpg',0x00,54),
(216,4,'https://res.cloudinary.com/det724qml/image/upload/v1795629756/the-sweet-lab/products/whccporw5kc52ymwlug9.jpg',0x00,54),
(217,1,'https://res.cloudinary.com/det724qml/image/upload/v1795629748/the-sweet-lab/products/vh7g3jgcvmnpe3clpdb6.jpg',0x01,55),
(218,2,'https://res.cloudinary.com/det724qml/image/upload/v1795629750/the-sweet-lab/products/dheihxcqzmhcptcu6lqc.jpg',0x00,55),
(219,3,'https://res.cloudinary.com/det724qml/image/upload/v1795629753/the-sweet-lab/products/fxvzlw6akep4ztpv5dh4.jpg',0x00,55),
(220,4,'https://res.cloudinary.com/det724qml/image/upload/v1795629756/the-sweet-lab/products/whccporw5kc52ymwlug9.jpg',0x00,55),
(221,1,'https://res.cloudinary.com/det724qml/image/upload/v1795629750/the-sweet-lab/products/dheihxcqzmhcptcu6lqc.jpg',0x01,56),
(222,2,'https://res.cloudinary.com/det724qml/image/upload/v1795629748/the-sweet-lab/products/vh7g3jgcvmnpe3clpdb6.jpg',0x00,56),
(223,3,'https://res.cloudinary.com/det724qml/image/upload/v1795629753/the-sweet-lab/products/fxvzlw6akep4ztpv5dh4.jpg',0x00,56),
(224,4,'https://res.cloudinary.com/det724qml/image/upload/v1795629756/the-sweet-lab/products/whccporw5kc52ymwlug9.jpg',0x00,56),
(225,1,'https://res.cloudinary.com/det724qml/image/upload/v1795629756/the-sweet-lab/products/whccporw5kc52ymwlug9.jpg',0x01,57),
(226,2,'https://res.cloudinary.com/det724qml/image/upload/v1795629748/the-sweet-lab/products/vh7g3jgcvmnpe3clpdb6.jpg',0x00,57),
(227,3,'https://res.cloudinary.com/det724qml/image/upload/v1795629753/the-sweet-lab/products/fxvzlw6akep4ztpv5dh4.jpg',0x00,57),
(228,4,'https://res.cloudinary.com/det724qml/image/upload/v1795629750/the-sweet-lab/products/dheihxcqzmhcptcu6lqc.jpg',0x00,57),
(229,1,'https://res.cloudinary.com/det724qml/image/upload/v1795629750/the-sweet-lab/products/dheihxcqzmhcptcu6lqc.jpg',0x01,58),
(230,2,'https://res.cloudinary.com/det724qml/image/upload/v1795629748/the-sweet-lab/products/vh7g3jgcvmnpe3clpdb6.jpg',0x00,58),
(231,3,'https://res.cloudinary.com/det724qml/image/upload/v1795629753/the-sweet-lab/products/fxvzlw6akep4ztpv5dh4.jpg',0x00,58),
(232,4,'https://res.cloudinary.com/det724qml/image/upload/v1795629756/the-sweet-lab/products/whccporw5kc52ymwlug9.jpg',0x00,58),
(233,1,'https://res.cloudinary.com/det724qml/image/upload/v1795629756/the-sweet-lab/products/whccporw5kc52ymwlug9.jpg',0x01,59),
(234,2,'https://res.cloudinary.com/det724qml/image/upload/v1795629748/the-sweet-lab/products/vh7g3jgcvmnpe3clpdb6.jpg',0x00,59),
(235,3,'https://res.cloudinary.com/det724qml/image/upload/v1795629753/the-sweet-lab/products/fxvzlw6akep4ztpv5dh4.jpg',0x00,59),
(236,4,'https://res.cloudinary.com/det724qml/image/upload/v1795629750/the-sweet-lab/products/dheihxcqzmhcptcu6lqc.jpg',0x00,59),
(237,1,'https://res.cloudinary.com/det724qml/image/upload/v1795629753/the-sweet-lab/products/fxvzlw6akep4ztpv5dh4.jpg',0x01,60),
(238,2,'https://res.cloudinary.com/det724qml/image/upload/v1795629748/the-sweet-lab/products/vh7g3jgcvmnpe3clpdb6.jpg',0x00,60),
(239,3,'https://res.cloudinary.com/det724qml/image/upload/v1795629750/the-sweet-lab/products/dheihxcqzmhcptcu6lqc.jpg',0x00,60),
(240,4,'https://res.cloudinary.com/det724qml/image/upload/v1795629756/the-sweet-lab/products/whccporw5kc52ymwlug9.jpg',0x00,60);
/*!40000 ALTER TABLE `product_images` ENABLE KEYS */;
UNLOCK TABLES;
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;

--
-- Table structure for table `product_nutrition_tags`
--

DROP TABLE IF EXISTS `product_nutrition_tags`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `product_nutrition_tags` (
  `product_id` bigint(20) NOT NULL,
  `nutrition_tag_id` bigint(20) NOT NULL,
  PRIMARY KEY (`product_id`,`nutrition_tag_id`),
  KEY `FKr1m0xyco050gpbtofs26nxeti` (`nutrition_tag_id`),
  CONSTRAINT `FKr1m0xyco050gpbtofs26nxeti` FOREIGN KEY (`nutrition_tag_id`) REFERENCES `nutrition_tags` (`id`),
  CONSTRAINT `FKsllduufawg25eyw2lljxwus7u` FOREIGN KEY (`product_id`) REFERENCES `products` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `product_nutrition_tags`
--

SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
LOCK TABLES `product_nutrition_tags` WRITE;
/*!40000 ALTER TABLE `product_nutrition_tags` DISABLE KEYS */;
INSERT INTO `product_nutrition_tags` VALUES
(3,1),
(5,1),
(8,1),
(13,1),
(20,1),
(21,1),
(23,1),
(24,1),
(25,1),
(28,1),
(30,1),
(33,1),
(36,1),
(38,1),
(44,1),
(48,1),
(51,1),
(53,1),
(57,1),
(59,1),
(2,2),
(3,2),
(8,2),
(16,2),
(20,2),
(21,2),
(25,2),
(28,2),
(30,2),
(33,2),
(38,2),
(48,2),
(57,2),
(1,3),
(2,3),
(3,3),
(4,3),
(5,3),
(6,3),
(8,3),
(9,3),
(10,3),
(11,3),
(12,3),
(13,3),
(14,3),
(15,3),
(19,3),
(25,3),
(26,3),
(27,3),
(29,3),
(31,3),
(32,3),
(33,3),
(34,3),
(35,3),
(36,3),
(38,3),
(39,3),
(40,3),
(41,3),
(42,3),
(43,3),
(44,3),
(45,3),
(46,3),
(50,3),
(52,3),
(54,3),
(55,3),
(57,3),
(59,3),
(1,4),
(2,4),
(3,4),
(4,4),
(5,4),
(6,4),
(7,4),
(8,4),
(9,4),
(10,4),
(11,4),
(12,4),
(13,4),
(14,4),
(15,4),
(16,4),
(20,4),
(21,4),
(25,4),
(26,4),
(28,4),
(30,4),
(31,4),
(32,4),
(33,4),
(34,4),
(35,4),
(36,4),
(37,4),
(38,4),
(39,4),
(40,4),
(41,4),
(42,4),
(43,4),
(44,4),
(45,4),
(46,4),
(48,4),
(52,4),
(53,4),
(54,4),
(55,4),
(56,4),
(57,4),
(59,4),
(13,5),
(16,5),
(23,5),
(26,5),
(30,5),
(47,5),
(51,5),
(7,6),
(8,6),
(10,6),
(15,6),
(17,6),
(18,6),
(19,6),
(22,6),
(24,6),
(25,6),
(26,6),
(27,6),
(28,6),
(29,6),
(33,6),
(35,6),
(36,6),
(38,6),
(47,6),
(48,6),
(49,6),
(53,6),
(56,6),
(57,6),
(58,6),
(59,6),
(60,6),
(1,7),
(4,7),
(10,7),
(31,7),
(32,7),
(34,7),
(39,7),
(40,7),
(42,7),
(50,7),
(52,7),
(55,7),
(58,7);
/*!40000 ALTER TABLE `product_nutrition_tags` ENABLE KEYS */;
UNLOCK TABLES;
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;

--
-- Table structure for table `product_variants`
--

DROP TABLE IF EXISTS `product_variants`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `product_variants` (
  `id` bigint(20) NOT NULL AUTO_INCREMENT,
  `is_active` bit(1) NOT NULL,
  `name` varchar(255) NOT NULL,
  `original_price` decimal(15,2) DEFAULT NULL,
  `price` decimal(15,2) NOT NULL,
  `sku` varchar(255) NOT NULL,
  `stock_quantity` int(11) NOT NULL,
  `weight_gram` double NOT NULL,
  `product_id` bigint(20) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `UKq935p2d1pbjm39n0063ghnfgn` (`sku`),
  KEY `FKosqitn4s405cynmhb87lkvuau` (`product_id`),
  CONSTRAINT `FKosqitn4s405cynmhb87lkvuau` FOREIGN KEY (`product_id`) REFERENCES `products` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=137 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `product_variants`
--

SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
LOCK TABLES `product_variants` WRITE;
/*!40000 ALTER TABLE `product_variants` DISABLE KEYS */;
INSERT INTO `product_variants` VALUES
(1,0x01,'Tiêu chuẩn (100g)',NULL,115000.00,'TSL-C1-P01-V1',52,100,1),
(2,0x01,'Tiêu chuẩn (100g)',NULL,125000.00,'TSL-C1-P02-V1',59,100,2),
(3,0x01,'Tiêu chuẩn (100g)',NULL,135000.00,'TSL-C1-P03-V1',66,100,3),
(4,0x01,'Tiêu chuẩn (100g)',NULL,185000.00,'TSL-C1-P04-V1',73,100,4),
(5,0x01,'Tiêu chuẩn (100g)',NULL,195000.00,'TSL-C1-P05-V1',80,100,5),
(6,0x01,'Gói 100g',NULL,210000.00,'TSL-C1-P06-V1',87,100,6),
(7,0x01,'Hộp 250g',NULL,483000.00,'TSL-C1-P06-V2',92,250,6),
(8,0x01,'Gói 100g',NULL,145000.00,'TSL-C1-P07-V1',94,100,7),
(9,0x01,'Hộp 250g',NULL,334000.00,'TSL-C1-P07-V2',99,250,7),
(10,0x01,'Gói 100g',NULL,155000.00,'TSL-C1-P08-V1',40,100,8),
(11,0x01,'Hộp 250g',NULL,356000.00,'TSL-C1-P08-V2',45,250,8),
(12,0x01,'Gói 100g',NULL,130000.00,'TSL-C1-P09-V1',47,100,9),
(13,0x01,'Hộp 250g',NULL,299000.00,'TSL-C1-P09-V2',52,250,9),
(14,0x01,'Gói dùng thử 80g',NULL,127000.00,'TSL-C1-P10-V1',54,80,10),
(15,0x01,'Hộp tiêu chuẩn 200g',NULL,283000.00,'TSL-C1-P10-V2',59,200,10),
(16,0x01,'Hộp gia đình 400g',NULL,522000.00,'TSL-C1-P10-V3',64,400,10),
(17,0x01,'Gói dùng thử 80g',NULL,162000.00,'TSL-C1-P11-V1',61,80,11),
(18,0x01,'Hộp tiêu chuẩn 200g',NULL,361000.00,'TSL-C1-P11-V2',66,200,11),
(19,0x01,'Hộp gia đình 400g',NULL,665000.00,'TSL-C1-P11-V3',71,400,11),
(20,0x01,'Gói dùng thử 80g',NULL,119000.00,'TSL-C1-P12-V1',68,80,12),
(21,0x01,'Hộp tiêu chuẩn 200g',NULL,266000.00,'TSL-C1-P12-V2',73,200,12),
(22,0x01,'Hộp gia đình 400g',NULL,490000.00,'TSL-C1-P12-V3',78,400,12),
(23,0x01,'Gói nhỏ 50g',NULL,52000.00,'TSL-C1-P13-V1',75,50,13),
(24,0x01,'Gói vừa 100g',NULL,95000.00,'TSL-C1-P13-V2',80,100,13),
(25,0x01,'Hộp lớn 250g',NULL,218000.00,'TSL-C1-P13-V3',85,250,13),
(26,0x01,'Hộp quà 500g',NULL,399000.00,'TSL-C1-P13-V4',90,500,13),
(27,0x01,'Gói nhỏ 50g',NULL,70000.00,'TSL-C1-P14-V1',82,50,14),
(28,0x01,'Gói vừa 100g',NULL,128000.00,'TSL-C1-P14-V2',87,100,14),
(29,0x01,'Hộp lớn 250g',NULL,294000.00,'TSL-C1-P14-V3',92,250,14),
(30,0x01,'Hộp quà 500g',NULL,538000.00,'TSL-C1-P14-V4',97,500,14),
(31,0x01,'Gói nhỏ 50g',NULL,121000.00,'TSL-C1-P15-V1',89,50,15),
(32,0x01,'Gói vừa 100g',NULL,220000.00,'TSL-C1-P15-V2',94,100,15),
(33,0x01,'Hộp lớn 250g',NULL,506000.00,'TSL-C1-P15-V3',99,250,15),
(34,0x01,'Hộp quà 500g',NULL,924000.00,'TSL-C1-P15-V4',43,500,15),
(35,0x01,'Tiêu chuẩn (100g)',NULL,135000.00,'TSL-C2-P16-V1',96,100,16),
(36,0x01,'Tiêu chuẩn (100g)',NULL,115000.00,'TSL-C2-P17-V1',42,100,17),
(37,0x01,'Tiêu chuẩn (100g)',NULL,120000.00,'TSL-C2-P18-V1',49,100,18),
(38,0x01,'Tiêu chuẩn (100g)',NULL,98000.00,'TSL-C2-P19-V1',56,100,19),
(39,0x01,'Tiêu chuẩn (100g)',NULL,165000.00,'TSL-C2-P20-V1',63,100,20),
(40,0x01,'Gói 100g',NULL,145000.00,'TSL-C2-P21-V1',70,100,21),
(41,0x01,'Hộp 250g',NULL,334000.00,'TSL-C2-P21-V2',75,250,21),
(42,0x01,'Gói 100g',NULL,105000.00,'TSL-C2-P22-V1',77,100,22),
(43,0x01,'Hộp 250g',NULL,241000.00,'TSL-C2-P22-V2',82,250,22),
(44,0x01,'Gói 100g',NULL,125000.00,'TSL-C2-P23-V1',84,100,23),
(45,0x01,'Hộp 250g',NULL,288000.00,'TSL-C2-P23-V2',89,250,23),
(46,0x01,'Gói 100g',NULL,110000.00,'TSL-C2-P24-V1',91,100,24),
(47,0x01,'Hộp 250g',NULL,253000.00,'TSL-C2-P24-V2',96,250,24),
(48,0x01,'Gói dùng thử 80g',NULL,100000.00,'TSL-C2-P25-V1',98,80,25),
(49,0x01,'Hộp tiêu chuẩn 200g',NULL,224000.00,'TSL-C2-P25-V2',42,200,25),
(50,0x01,'Hộp gia đình 400g',NULL,413000.00,'TSL-C2-P25-V3',47,400,25),
(51,0x01,'Gói dùng thử 80g',NULL,118000.00,'TSL-C2-P26-V1',44,80,26),
(52,0x01,'Hộp tiêu chuẩn 200g',NULL,264000.00,'TSL-C2-P26-V2',49,200,26),
(53,0x01,'Hộp gia đình 400g',NULL,486000.00,'TSL-C2-P26-V3',54,400,26),
(54,0x01,'Gói dùng thử 80g',NULL,81000.00,'TSL-C2-P27-V1',51,80,27),
(55,0x01,'Hộp tiêu chuẩn 200g',NULL,180000.00,'TSL-C2-P27-V2',56,200,27),
(56,0x01,'Hộp gia đình 400g',NULL,332000.00,'TSL-C2-P27-V3',61,400,27),
(57,0x01,'Gói nhỏ 50g',NULL,71000.00,'TSL-C2-P28-V1',58,50,28),
(58,0x01,'Gói vừa 100g',NULL,129000.00,'TSL-C2-P28-V2',63,100,28),
(59,0x01,'Hộp lớn 250g',NULL,297000.00,'TSL-C2-P28-V3',68,250,28),
(60,0x01,'Hộp quà 500g',NULL,542000.00,'TSL-C2-P28-V4',73,500,28),
(61,0x01,'Gói nhỏ 50g',NULL,51000.00,'TSL-C2-P29-V1',65,50,29),
(62,0x01,'Gói vừa 100g',NULL,92000.00,'TSL-C2-P29-V2',70,100,29),
(63,0x01,'Hộp lớn 250g',NULL,212000.00,'TSL-C2-P29-V3',75,250,29),
(64,0x01,'Hộp quà 500g',NULL,386000.00,'TSL-C2-P29-V4',80,500,29),
(65,0x01,'Gói nhỏ 50g',NULL,76000.00,'TSL-C2-P30-V1',72,50,30),
(66,0x01,'Gói vừa 100g',NULL,138000.00,'TSL-C2-P30-V2',77,100,30),
(67,0x01,'Hộp lớn 250g',NULL,317000.00,'TSL-C2-P30-V3',82,250,30),
(68,0x01,'Hộp quà 500g',NULL,580000.00,'TSL-C2-P30-V4',87,500,30),
(69,0x01,'Tiêu chuẩn (100g)',NULL,79000.00,'TSL-C3-P31-V1',79,100,31),
(70,0x01,'Tiêu chuẩn (100g)',NULL,85000.00,'TSL-C3-P32-V1',84,100,32),
(71,0x01,'Tiêu chuẩn (100g)',NULL,89000.00,'TSL-C3-P33-V1',92,100,33),
(72,0x01,'Tiêu chuẩn (100g)',NULL,75000.00,'TSL-C3-P34-V1',99,100,34),
(73,0x01,'Tiêu chuẩn (100g)',NULL,82000.00,'TSL-C3-P35-V1',44,100,35),
(74,0x01,'Gói 100g',NULL,88000.00,'TSL-C3-P36-V1',52,100,36),
(75,0x01,'Hộp 250g',NULL,202000.00,'TSL-C3-P36-V2',58,250,36),
(76,0x01,'Gói 100g',NULL,78000.00,'TSL-C3-P37-V1',59,100,37),
(77,0x01,'Hộp 250g',NULL,179000.00,'TSL-C3-P37-V2',65,250,37),
(78,0x01,'Gói 100g',NULL,92000.00,'TSL-C3-P38-V1',65,100,38),
(79,0x01,'Hộp 250g',NULL,212000.00,'TSL-C3-P38-V2',72,250,38),
(80,0x01,'Gói 100g',NULL,95000.00,'TSL-C3-P39-V1',73,100,39),
(81,0x01,'Hộp 250g',NULL,218000.00,'TSL-C3-P39-V2',79,250,39),
(82,0x01,'Gói dùng thử 80g',NULL,71000.00,'TSL-C3-P40-V1',80,80,40),
(83,0x01,'Hộp tiêu chuẩn 200g',NULL,160000.00,'TSL-C3-P40-V2',86,200,40),
(84,0x01,'Hộp gia đình 400g',NULL,294000.00,'TSL-C3-P40-V3',91,400,40),
(85,0x01,'Gói dùng thử 80g',NULL,76000.00,'TSL-C3-P41-V1',86,80,41),
(86,0x01,'Hộp tiêu chuẩn 200g',NULL,169000.00,'TSL-C3-P41-V2',93,200,41),
(87,0x01,'Hộp gia đình 400g',NULL,312000.00,'TSL-C3-P41-V3',98,400,41),
(88,0x01,'Gói dùng thử 80g',NULL,68000.00,'TSL-C3-P42-V1',94,80,42),
(89,0x01,'Hộp tiêu chuẩn 200g',NULL,152000.00,'TSL-C3-P42-V2',100,200,42),
(90,0x01,'Hộp gia đình 400g',NULL,280000.00,'TSL-C3-P42-V3',44,400,42),
(91,0x01,'Gói nhỏ 50g',NULL,47000.00,'TSL-C3-P43-V1',40,50,43),
(92,0x01,'Gói vừa 100g',NULL,86000.00,'TSL-C3-P43-V2',46,100,43),
(93,0x01,'Hộp lớn 250g',NULL,198000.00,'TSL-C3-P43-V3',51,250,43),
(94,0x01,'Hộp quà 500g',NULL,361000.00,'TSL-C3-P43-V4',56,500,43),
(95,0x01,'Gói nhỏ 50g',NULL,48000.00,'TSL-C3-P44-V1',46,50,44),
(96,0x01,'Gói vừa 100g',NULL,87000.00,'TSL-C3-P44-V2',53,100,44),
(97,0x01,'Hộp lớn 250g',NULL,200000.00,'TSL-C3-P44-V3',58,250,44),
(98,0x01,'Hộp quà 500g',NULL,365000.00,'TSL-C3-P44-V4',63,500,44),
(99,0x01,'Gói nhỏ 50g',NULL,47000.00,'TSL-C3-P45-V1',54,50,45),
(100,0x01,'Gói vừa 100g',NULL,85000.00,'TSL-C3-P45-V2',60,100,45),
(101,0x01,'Hộp lớn 250g',NULL,195000.00,'TSL-C3-P45-V3',65,250,45),
(102,0x01,'Hộp quà 500g',NULL,357000.00,'TSL-C3-P45-V4',70,500,45),
(103,0x01,'Tiêu chuẩn (100g)',NULL,450000.00,'TSL-C4-P46-V1',61,100,46),
(104,0x01,'Tiêu chuẩn (100g)',NULL,385000.00,'TSL-C4-P47-V1',67,100,47),
(105,0x01,'Tiêu chuẩn (100g)',NULL,420000.00,'TSL-C4-P48-V1',75,100,48),
(106,0x01,'Tiêu chuẩn (100g)',NULL,690000.00,'TSL-C4-P49-V1',82,100,49),
(107,0x01,'Tiêu chuẩn (100g)',NULL,495000.00,'TSL-C4-P50-V1',88,100,50),
(108,0x01,'Gói 100g',NULL,360000.00,'TSL-C4-P51-V1',96,100,51),
(109,0x01,'Hộp 250g',NULL,828000.00,'TSL-C4-P51-V2',41,250,51),
(110,0x01,'Gói 100g',NULL,480000.00,'TSL-C4-P52-V1',42,100,52),
(111,0x01,'Hộp 250g',NULL,1104000.00,'TSL-C4-P52-V2',48,250,52),
(112,0x01,'Gói 100g',NULL,340000.00,'TSL-C4-P53-V1',48,100,53),
(113,0x01,'Hộp 250g',NULL,782000.00,'TSL-C4-P53-V2',55,250,53),
(114,0x01,'Gói 100g',NULL,550000.00,'TSL-C4-P54-V1',56,100,54),
(115,0x01,'Hộp 250g',NULL,1265000.00,'TSL-C4-P54-V2',62,250,54),
(116,0x01,'Gói dùng thử 80g',NULL,251000.00,'TSL-C4-P55-V1',63,80,55),
(117,0x01,'Hộp tiêu chuẩn 200g',NULL,560000.00,'TSL-C4-P55-V2',69,200,55),
(118,0x01,'Hộp gia đình 400g',NULL,1032000.00,'TSL-C4-P55-V3',74,400,55),
(119,0x01,'Gói dùng thử 80g',NULL,756000.00,'TSL-C4-P56-V1',69,80,56),
(120,0x01,'Hộp tiêu chuẩn 200g',NULL,1691000.00,'TSL-C4-P56-V2',76,200,56),
(121,0x01,'Hộp gia đình 400g',NULL,3115000.00,'TSL-C4-P56-V3',81,400,56),
(122,0x01,'Gói dùng thử 80g',NULL,336000.00,'TSL-C4-P57-V1',77,80,57),
(123,0x01,'Hộp tiêu chuẩn 200g',NULL,750000.00,'TSL-C4-P57-V2',83,200,57),
(124,0x01,'Hộp gia đình 400g',NULL,1382000.00,'TSL-C4-P57-V3',88,400,57),
(125,0x01,'Gói nhỏ 50g',NULL,201000.00,'TSL-C4-P58-V1',83,50,58),
(126,0x01,'Gói vừa 100g',NULL,365000.00,'TSL-C4-P58-V2',90,100,58),
(127,0x01,'Hộp lớn 250g',NULL,839000.00,'TSL-C4-P58-V3',95,250,58),
(128,0x01,'Hộp quà 500g',NULL,1533000.00,'TSL-C4-P58-V4',100,500,58),
(129,0x01,'Gói nhỏ 50g',NULL,154000.00,'TSL-C4-P59-V1',89,50,59),
(130,0x01,'Gói vừa 100g',NULL,280000.00,'TSL-C4-P59-V2',97,100,59),
(131,0x01,'Hộp lớn 250g',NULL,644000.00,'TSL-C4-P59-V3',41,250,59),
(132,0x01,'Hộp quà 500g',NULL,1176000.00,'TSL-C4-P59-V4',46,500,59),
(133,0x01,'Gói nhỏ 50g',NULL,413000.00,'TSL-C4-P60-V1',99,50,60),
(134,0x01,'Gói vừa 100g',NULL,750000.00,'TSL-C4-P60-V2',43,100,60),
(135,0x01,'Hộp lớn 250g',NULL,1725000.00,'TSL-C4-P60-V3',48,250,60),
(136,0x01,'Hộp quà 500g',NULL,3150000.00,'TSL-C4-P60-V4',53,500,60);
/*!40000 ALTER TABLE `product_variants` ENABLE KEYS */;
UNLOCK TABLES;
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;

--
-- Table structure for table `product_vectors`
--

DROP TABLE IF EXISTS `product_vectors`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `product_vectors` (
  `product_id` bigint(20) NOT NULL,
  `content` text NOT NULL,
  `content_hash` varchar(64) NOT NULL,
  `embedding` vector(384) NOT NULL,
  `updated_at` datetime NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`product_id`),
  VECTOR KEY `idx_product_vectors_embedding` (`embedding`) `DISTANCE`='cosine'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `product_vectors`
--

SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
LOCK TABLES `product_vectors` WRITE;
/*!40000 ALTER TABLE `product_vectors` DISABLE KEYS */;
INSERT INTO `product_vectors` VALUES
(1,'Tên: Socola Đen Bến Tre 70% Nguyên Chất. Danh mục: Socola. Thương hiệu: Cacaovita. Giá từ: 115000.00 VND. Nhãn dinh dưỡng: Gluten-Free, Organic, Vegan. Dị ứng: Không. Thành phần: Cacao Bến Tre 70%, bơ cacao, đường dừa hữu cơ. Mô tả: Socola Đen Bến Tre 70% Nguyên Chất được chế biến thủ công từ nguyên liệu tuyển chọn, phù hợp xu hướng ăn uống lành mạnh tại The Sweet Lab.. Calories: 540,0 kcal, Sugar: 22,0g, Protein: 8,2g, Carb: 42,0g, Fiber: 11,0g, Fat: 36,0g','ea4bfc3159ffdd0f34a0197593c7a09f96dee8c03edadaeddd4d9ffb771fcdf3',0xEE202FBD83997FBCB359EFBDEC70E5BB249CD2BABAE5593C88720B3EBC93313EA6F5B93C34EE90BD88AA553E40168DBE063D7DBEDD757FBDF8D9473D7A36AFBD8732D1BBB707903DD8D4D8BD88132BBEEA80D2BD3651CFBC0A7DCC3C0844193DD76AEA3C32CCE3BD9F5C853D000FC53CE1AD873CEAA4DEBD0D1DACBBBD88583E5091283E4112DEBCEB11433D4421BFBD42339BBC2AC07CBE9DB78D3D890CE9BC8462C6BD4C58ACBCFC7405BEB6DEF5BD37EABA3D1C14F63C5145C1BC6DDB2B3DFD85223D73F23A3DFD107CBD971F013EFEF06ABDD5BB163E63F0FFBB25722A3CC9E840BD5175443DE4A3423CE501CB3D53B16C3D48E2C93B8A8408BEE108D0BDAAADB1BCC678A7BDFE3F8FBD0AD17ABCD1EFEEBD71C77EBDC943C83D289FAABDCF21203CFBAAB3BC9B5337BD5095D53DCF5444BD44BA4CBBD7444B3D465280BD7D428E3D8AF6AD3DA421073E5ECFEB3B406D78BBF48A2D3D206AB2BC47D2AD3D4ADF463C3EF2E5BD17AC1C3DD17F133E5703373D8B64BD3D657341BD7CE991BD856D873C8B537BBDD34CDABDA15E9B3DC2DBBFBC66D2C43D16403B3D90C338BC3D4522BE8EB5B13D87F13C3DEBEEBA3D6466133E9497E53D1F43ADBDD2BF763D01A29ABD0FAEFCBDC0C34FBDCE7493BC74D8F83BEE7178BDC6EF3B3CF52A2A3CD033B13CFCB3FFB9C04D48BD5A2818BDC89D07BDC407F2BDDFDF643EE4B51B0B86893CBB8E77903DC6BA893D5CF37FBD8C1F023C13B937BD3B1745BE56C22DBDCD632B3CB08CD9BD7E6807BE9E7765BD7C0A07BE88CD103D56B4963CD4E373BB3CD91ABC5E27E8BD5201133EA957C03C3AFA16BE53A8A0BC243248BD567FFF3D564A093EE72D77BD266BEABD6A5C00BE1A4391BD3CFFB63C927B343EED20863CD8FA06BEE46F9CBD9DEA3DBE763279BD1F81D83DCE0D9C3D36E145BE2FAB383E44224C3EB15D9E3CB3AD2D3ECDADF7BB284FD0BCF9C73BBD3083A43D7C7761BD1BDB1B3E0750B43DC44C76BE941B92BC441887BE5403BC3D8A1CD83D06914CBE68F2E73AC323B03CE09263BC9D098FBD4463FD3D998C43BD80CDE0BA37DC5CBD978409BE36C324BBAA729DBD92A780BD75DC483D0E9543BD2AA930BEB872A2BD59790B3E90C22CBD69D0A4BDA27008BD9966653DD3D30D3C0EB6B73CC073283D363AAD3DFC697DBBA258C5BDF26AD6BC578DBFBC09E1033E916D4EBD18D74DBD75FB3A3D2B409A3DDA3945BD7F41C03DED93C53D152AFA3B5B1F03BEC42E048BC6A6103C6C79233D808C83BD939FE33DFD95F63BBE8F86BC34D1AC3CE8DE423AAC71D73DD87603BD2457AE3CDE9651BDC1DFF23DFF5F42BD068A70BDB2E38A3EDED691BC6E84033E3E54E3BCD2CD31BCE795C4BC1A34A03D7C99BC3D047E09BDC62FA73B0D468F3D1FA2153EB33B88BCBF43FB3DA6698CBCB41B793D62987CBE8793E0BD3149F43DC4FEC33C163E04BE7EF9143E3861643DBCD472BD0885F73D7E0A52BC6E4FE1BC1DBEACBD4472453D94ACBCBCBC398CBDF636A33D71B014BE3A42A2BC72BAA1BC6A75C23E523FF13DCC7CBABD407815BC8CE5913DCB3BB03DB3D5AD3C411F80BD03604BBE56EF06BE7A9E6A3DAD8F223EE3DB283DB32316BE873F513EF2179E3D78D121BEB1EFBF3DF09C243E70F220BDB489943D4A0134BE9CC8CA3D32029DBC656261BD6372253DAE3FB9BC1CF9793D5C9FDF3D3513413DEFC920BEF768CBBD302F2C3B606F963D936A03BE663A463D442F34BD1473A33BBAE94B3E606FFE3DA35AEB3C88A20D3D04CB443E1AA2D93D6AA6173E24D3D9B32DADD43D21F3BFBEEDC21CBEF621A43DDEDB533ED7CF7B3B55922ABDD8A9EBBD6C84AC3D70CDF93D2C3B0ABE9A64E93D02498DBE0D909A3D5A1F6BBCECAA0CBB0E826CBD9BDF023E5D51A9BB206309BE916204BD80FC0ABC19828CBDA17FD7BDBA73863C8268DABBE7A188BD7E217D3CAA5701BE598E2B3C1455E2BCFC0BDBBCBCA7A4BD652300BE5F54EE3DF696FBBCD43E863CF49326BCD249C6BD768150BD3D57ED3DDED57ABD14879CBB3E28033D35FD1B3DC30B27BDFCB6F43DA21412BD6C6EB73D9A5D2EBD0E4691BD141A84BCA884033E3A84253DDE7B2BBE24EFF83D5FF7073CBA9EB3BCA0F7CE3DDC5239BD9C122E3D18D9BE3D9D1D02BEE938B3BD,'2026-12-03 06:58:54'),
(2,'Tên: Socola Đen Bến Tre 85% Ít Ngọt. Danh mục: Socola. Thương hiệu: Cacaovita. Giá từ: 125000.00 VND. Nhãn dinh dưỡng: Gluten-Free, Vegan, Keto. Dị ứng: Không. Thành phần: Cacao Bến Tre 85%, bơ cacao nguyên chất, mật hoa dừa. Mô tả: Socola Đen Bến Tre 85% Ít Ngọt được chế biến thủ công từ nguyên liệu tuyển chọn, phù hợp xu hướng ăn uống lành mạnh tại The Sweet Lab.. Calories: 560,0 kcal, Sugar: 11,0g, Protein: 10,5g, Carb: 28,0g, Fiber: 14,0g, Fat: 44,0g','1d22f084eb8835d510a8c70e2bcf4cf98f6193bae125357e70596f7035e145ad',0xEDE63FBDBA432A3D6065FEBDD6201CBC851974BB6093F2BBE8881D3EA2D7723E3E59293D3E2787BD7C8D3D3EBD4571BED1E36FBE905271BD3C2D283DBE41D7BD1F79C2BB8036D73DAD02DCBDE29D4CBEDEF6B3BD1230EFBC0A1BF43C1CBB893B044E2B3D9346B7BD7336873D2A669EBB2AB4913C4045C9BD57B884BC752B243E9B6C143E2A1D3FBD43BEA5BB4730F5BD16981BBC454F7EBEFE398D3D145214BDFED8A1BD36BB4EBC52F02ABEF81CD0BD5E2EE53DF543263D0587C1BBD9E0133DA4D3E63CE0C9963D187785BDBBFA013E10AEC8BC2A88D33D13032A3CA9473DBCCA25D3BC17E9BD3C92B8893CB723B63DD96F6F3D4400393D195E22BE27C9B8BD3517A33C67B5B1BD762B56BDCD9B08BDE56313BE014B23BDC865FD3D61928CBDCF3B813C404558BDCB559FBD3B22E03DA21113BD4F92F03C1583213DC62A32BD8EA7E73D84346D3D16AE113E2A579E3CC47BFA3CE18D1A3D98AF3BBC0481B83D8D71A43C337AD3BD5FBE763D42D7013E8187E73C7323A33DC3E2FABC1E27A7BDD28D13BC3BF2BDBDC521ECBDBAD28F3DE3091EBD5C4D8D3D3402873D72639BBBCC7D28BE52B18D3DECC88C3DF98F9D3D3074293EBC34F73D1D90E4BD13D0003D9EB8E6BD01BEF8BD983ABFBD35B31CBDA8C82C3A3F2641BDC8C6CE3C65E49A3C50DA033C0858253D0B727DBDD059F4BC0A82B5BC5D38DABD7FDE473E6DCD120BF03FA4BB9000753DD645783D9EACC8BD352B07BCFF9DBCBC31AB49BEBD5B8FBDFA355E3CD0F8CDBD7D7609BE63FC8CBDAD49BABD064A1F3D9A751A3D28271B3B603EC0BC66C8D8BD4447EF3D42810F3D9A410CBEA0AA0CBDF9E1C9BCC715C93D61A3D83D243A6EBD78C0FABD77C7BCBDC79FC6BD415DE83C6CFC0F3E19B0AF3C1E7505BEF95EBEBD4DC63EBEA2F367BDB73BF03D65C6C53D623A25BECE0A473E2B42583E48BA8D3CD3242B3EA89D783BA89AACBCE7F54BBC8D9A9A3D188E66BDF655393ED44EAB3DA43971BE8B6EA5BC86A37CBE0075B33D70A6FB3D482126BE942A023C07571D3D28E7163A2AFB9FBD8B8B0B3E152D8EBDF7F3FA3CDF984EBD7A630ABE14350D3DEBA477BD155F66BD744F283D2E6B31BD1BDD3ABE7AA284BD555AFD3D7C3413BD13A999BDA2848CBCA01D5A3D57F0233CCDA358BC3A4D1E3DA913893DDCBA85BCA67B8BBDFE3651BD27DE3B3C4F6E133EA0CC49BD01861ABDA3388C3C65E28F3D59803ABCDC27863DA1B18B3D76E0193D7653DCBD0264FE8A0728233C7E1A7C3DC84650BD821FE63D1556B0BCE379AABC1C96483BEB8E363CDB3FD13DACF9593C20AB013DEBB72BBDE36BD93D03F66CBD40038DBDD69B833ED95C19BDD2C8023E9F5304BC3CFE1FBD664E94BC5216913DC974B93D1EAD3DBDBE6DF3BB1501413DF951F13D1A2A06BD2F98CD3D3FBD85BD81D6DF3CD00879BE8EE37EBDA06AB23D957DA03C740DE8BD4F93053E7D62473DB16918BDFC7E003E48110DBD9AABC2BC38A9B0BDBE7E623D1EA2A0BC16C19CBDAA7FC23D242A27BEF376DABCD66D06BD73B4CA3EDD66D83D4EC6AABD6DB67A3CCF05BE3D45B1C73DB55E713CDF5928BD152970BE7896F5BD24AEAC3D3173213E403C8F3D17B60ABE5178433ECED69C3DDDB303BE36A2AE3DD980203EB80FBDBB4559833D423319BE654DB23D684576BAEBAB9FBDC34A6F3DBC4C3E3C18AFA93D1733EF3D106CEA3CE4CE21BEE75FC5BD7F83FBBC20C1EE3C307223BE94E4C53CC45B91BA392FA2BCDC8D313E375FEB3DCE7081BCD6199F3DC1763E3E1DF0F33DF1F5083E5BFED9B362C7DF3D355EB9BEB1E730BE82ECC63D2F17403EEA82EF3B67381ABD32B8E0BD49DE803DA72F043EB7EF0FBEC05DCF3D855290BE023D703D0392AABCECF7693B9A197CBD1DB72E3E503184BAB7D518BEE3D039BD25DE9D3B3236E9BC69371BBE931FE33C63CA0E3B7689AFBDC19A323BEA97F2BD5ADD533C848F1BBD49673EBDA053B1BDDCCE17BE4A282B3DFC29043B3AD6AB3C2E75B63BDCD38FBDDE3A8DBD0209FD3DCE4786BD245FA83B6837413D68E6DA3C74B027BD0CF5033E757574BCBE60C93D705D69BDB05F82BD1B11B33B77D6B33D27FA5D3DB71730BED109043EC7D7A1BC9D71FDBC47F4A43D11A1DABCD33DC13C121E473DFE5906BE17298CBD,'2026-12-03 06:58:54'),
(3,'Tên: Socola Đen 100% Cacao Nguyên Bản. Danh mục: Socola. Thương hiệu: Cacaovita. Giá từ: 135000.00 VND. Nhãn dinh dưỡng: Gluten-Free, Sugar-Free, Vegan, Keto. Dị ứng: Không. Thành phần: 100% hạt cacao Bến Tre rang mộc. Mô tả: Socola Đen 100% Cacao Nguyên Bản được chế biến thủ công từ nguyên liệu tuyển chọn, phù hợp xu hướng ăn uống lành mạnh tại The Sweet Lab.. Calories: 585,0 kcal, Sugar: 1,5g, Protein: 12,0g, Carb: 16,0g, Fiber: 16,0g, Fat: 50,0g','c119ec24d07f0dc56f5792ce2acb0bb5a1b7605eacb30ee0278cc2f4c6c74252',0xC57B8FBD916A0B3C2F32C0BDAB3319BD80B0BC3B41A1A43CE202BC3DE0B30F3EFB7F093D94B28FBC820F563EA7A998BE78E490BEFAEB76BD450B883CCF17DABD66298D3C23290A3E9D43E4BDB3F93FBE9471A63B980B31BDCE8C2ABC6AFFD63D47A00CBD3F0058BD232C9F3D28543B3DBE740D3C4F7709BEF28268BD5AAAE43D76B52B3E369E1BBD109FB6BBD9AE85BDF9EBD73BDA6487BE3470EE3D9F18ACBDD8ADEABD50CF013C3F6C30BED613C7BD174DDE3D7F48783CD88124BD58F3673D7BB2333DA53ECF3C0CDEBABDF621DB3D3FE59FBD70B5C43D1BCC2D3C16B189BDB0B95C396E54A93D64A8703D991B053E24712C3DAA5094BCDF0013BE19B895BD7C3FA83A10C329BE1C8116BE501040BDA4F2A5BD7A17103D67D33D3D67330EBE1529F13DBE28EABCDD2598BD7D2D0B3E1F2742BD9EAF323D39CA313D884081BD10FD813D22E59E3D509A303E9DEE53BCB0B301BD4ED5EF3C174E15BD9EEE3C3DA3BA803D4B9AD5BD791B873DD6341F3ED863813D9EA7BD3D4DAD1FBD3218F7BDE3FC253DA537B4BD88387EBD420C623DB46D843C75ADF53DE8EB903DF01C04BDB20BAABDABC9DB3DB61BD23C830B003DA3E61B3E5BF43C3EF63DAFBD73D0EB3D9F0402BE7C57ECBDD9DDC3BD10B8AC38CEA6A1BCA25C6CBD5C0C103C9D374B3DFA214CBD40D785BDC15465BD69BED1BD6FFE9CBCDAE916BEF0E3613E54660F0BCB43CBBC3EFB4D3CF3351C3DC29CE7BD8261513D7B0F7BBDB24244BE285238BDF8227FBC9DCB4DBDE62976BBA4F233BC192031BE6EA1BC3DDD9A5F3DDAF251BC5FBC23BC833432BED624263E54444F3C2F43F8BD6DEFF1BCC36452BD7CB70B3EECA93C3D1201CBBC26151CBE43A30ABE3D7599BDE67D483D29C52E3E32A88B3DAE2803BEF71B8BBD5CE273BE5CA547BD72E8203E9735793D319227BE67FD3A3E80825F3E6DD02C3D4A73353E135DDFBC58A598BDE1E70ABD3C5A6E3D30BC95BCFAEC663E04B7EE3D94CA68BE025F84BD9C3E6EBEFC36AC3D94630F3E0E7454BEAAFC86BD6A83333DDA04D93BDB1FEBBD3247023E972179BDF76D9B3D3CDCC23BDF8021BE30612ABD47B1C5BDD88C18BCA705733DA23A27BD571932BE33F119BD9C15073E5C722EBD5D62E1BDEEDDA5BD0251BF3D4B1D843D1961F3BCE44E273D8C88B73D0DDF8B3A4683BCBDBC7AA0BC072D8BBCC1FF543EAC1A36BDFE4B1E3D0479943CDF18853DF15ABBBD8625B83D0034A03DC89DB63D037E21BEF947F98A3BB4773D202154BB1D9F643C107AE13D7E43993C2033B3BCE9AF7BBD415EB7BC323AA83DBE7BDBBCF4A16E3CCEE20DBD87BA183E2B4B09BD62A6D4BDAE204F3E7E9E9B3B19C4043E8286E9BD58A130BC09BFF9BC3989003E9704853D5C382FBDEA10AFBCDEADB03DE3AE1A3EB02FEA3CE2B8B33D6E52BFBC89F4383DE1C54ABEA47DB0BDAE12F73D62628A3DC8B15ABE229E073E654BD33DC1D78FBD493E293E08D141BC2728923CF8F20DBE5E3CA13D0A2284BC8B7245BD72EDF53DDDA1FBBDE347543D38B58FBAF8D4B93EAB18663D088EC1BD2EA9563DD736803D4992DC3D70F7453DBBF29BBD1F9E50BEBE52ADBD9B8B903CD3501B3E4A17F13B36632DBE1BD7813EBE9DF63DDBF121BE7072AF3DDB3E623E5C35F9BCD303013E353BEBBDF7F0DA3DF442B83A10434BBDC837393DD4528CBC8A88833DF085923D6476053D7C9294BD0F1A79BD2B18633CD42F6A3D0A89D1BD7B06753D2F56ECBDCFAA69BDEA3F2C3E9E2CC13D83A1823D26A5A03B447DF23DB1919F3DAA97083EA5ABD8B3EC08B73D3142B9BE5D2DDEBDC5DBE33D5227383EBF66B13DDDBF56BD93EE0DBEF943163D7280F43D40E6ADBD88B4143E674E73BE1587D53DFDAF65BD0B8128BD0A9A02BBCF8A3F3E3F411D3BE893AABD2BB81ABEA88B4FBD5592C9BC12ED1BBE5C93A5BA34E4053DDC90BBBD8EC4FCBC14AD10BE90C4CD3C56CE74BD5443A5BC6468DBBC52EAD6BD4F7A993D9EF8AABCE313073DF0992ABDA89A20BEB0ED06BE9C280C3E67F1E0BD5298F73C02230C3D252216BD302A7BBD732FF33DA62DF23CDFD6E13D2125A73CF4A0D3BD5C41243C8C5ACD3D0415A53C840A42BE2196BE3DC639103CFBDCBFBCDE6D163D15BC6DBD7C101C3E6DABCA3C2019CFBD18FDEBBD,'2026-12-03 06:58:54'),
(4,'Tên: Socola Tươi Nama Dừa Hữu Cơ. Danh mục: Socola. Thương hiệu: PureChoc Artisans. Giá từ: 185000.00 VND. Nhãn dinh dưỡng: Gluten-Free, Organic, Vegan. Dị ứng: Không. Thành phần: Cacao nguyên chất, nước cốt dừa hữu cơ, mật hoa dừa. Mô tả: Socola Tươi Nama Dừa Hữu Cơ được chế biến thủ công từ nguyên liệu tuyển chọn, phù hợp xu hướng ăn uống lành mạnh tại The Sweet Lab.. Calories: 490,0 kcal, Sugar: 18,0g, Protein: 5,5g, Carb: 34,0g, Fiber: 6,5g, Fat: 35,0g','d20bbb20ed3335ff21ac7cbac3e61b4151c91074520504ed64819330788bd9c7',0x9D6D18BEDEEAAD3CC365F1BD29A6733BEA979ABC723508BC4D180C3E9FDD0B3DA50369BCC24AC4BDB72C8C3E8F010DBE868731BE15FCDDBD4FAEF23C1D6E12BDB0B614BCAFD0A83DCBAA30BDA69644BE8DA557BDBA9BC9BB72E0BE3C7D12953DF1BB673D921FABBD406982B947304F3D78CB233CF45B653B140A1E3A0A2F8E3E7F51113E4289933CC5EF003E424E98BD9080153D1CC545BE00B96B3D57FAB13C238605BD993287BDF44950BDA8B42FBEDAE6E53CCC4030BC000CD6BC28FDCABCDA95BB3BE5EC983B1CFBEDBDD826E03DED8AF6BD7FE3223D7A0085BD4B2756BD665435BC1B6533BC9E9769BD398FB03D676818BDB46B4EBC1FE806BE91C9543D7742D73C8225B3BC16E3B83B8BA5E7BC047925BE0C3F03BDD06D9A3DE5E2F0BDE1AABEBB919D233D078AD1BD53D0153D4F525FBD66E0ED3B9159C83CE28FF2BD025B9BBC07709A3DEC572A3EA4A388BD2C745DBD0103BA3D9A8A6ABD61E1153D5B04E53C96600BBED14D5FBDDA75073E80D7353D18E6823C6DFA17BB10E4C1BD8B5B82BDF3EF04BD9E1BFEBDC81A8D3D72AE51BB6CE2CA3D3E56083DC28346BD4A4222BEA6B0C63D0C0F363D7407943C4D27AA3DB01C1C3ECF12F9BD40AFC33C9C7397BD81A20EBE4603FBBCF619F33C2E08093D80D240BD1D43FC3C3876C4BBECA57DBD8080F3BDD61A68BDB245A0BD86B46CBDAE3CDEBD5316013EC0260E0B1510F03DA695993DD88F033ECFAA3ABD1CD25A3D02B983BD46AED9BDA03CEEBD979116BD6DF1DABCBC2199BD2A7B45BC3495B6BD9C688D3DAE1C113D249391BA4E00CB3C86F98EBDB8C2F73D5A88353D8813BFBDF0062C3C813DCA3CE435283DF33F573DD0367ABD2D9D17BE42CB62BD2E3995BC23B2553D97041C3E86ADAABB66B0EEBCF7CA9ABDF4111BBEE1471ABD1EF8DDBC04DCB9BBD85456BD50651B3EE2C5233ECD82C0BC3FD8283EB4CE943DBC1F2F3DE1C6003D1C922A3D0D4D8BBDB2F2163E13409D3C533F55BE1A1D82BCD11A72BE0911003DD688263E029C24BEA64E403D169AC13CEFF3FDBBF31E19BC2F489B3DD61792BC865965BD3FD841BD20D4C2BDEDE64FBB2EA347BDDAD3653D6C8FE23DA049ACBD287A0CBD174CC2BD818184BC7FAC9DBC4411B7BCBE7F363CE4E4053E5AA7AEBD3F37203D0A6BAD3C92F8C13D2C651E3D6B0EC4BC0326103DF76D24BD0966B33DD9D1DCBC94F9D5BCDEBD2F3D5E10BD3B7635F3BC27C0A83D6E14F93D06796FBD342BD1BD5C93FF8AB8C08E3C35131E3DEE67F7BD3C66673D4E187F3C8A13B1BDEE64AE3B8408A7BADF105E3E2246923CE019BAB94206E3BDB357233E189CE7BDB5F188BDA8D6543EA4FE603DCC00BC3DB20075BA6A6C8BBC527C63BD44F8023D2F2CE63DD1363EBDADB0583CB6434A3D5C7FBD3DF2C72EBD4045633D80CBE2397A878A3C705777BE3801BFBDF60C0B3EDA27353D9FEBC3BDECC53D3E00D8323ABAA88FBD28CEBC3C780E2BBDA18E66BDB89DE63BD3B1953D43DF7DBD0C40D2BD960966BDBABEF0BD7A190FBEBE3417BD7FA77B3E8E77DE3DE70F5EBD266D0EBD3D21813DEA457A3D6A71723D5D1C1C3C452060BE1E01DBBDAC16633D62611B3E5875B5BD7981563CEE1FFC3D7E9F7A3DFB4D23BD811F913D1891763CB67557BD0A08CEBCCF3933BE2E277DBDFBA116BDBE740EBECDBB98BC8E4768BD77E9BD3D9410933DE9E2D93CDBE1DABDF6373BBEFD8647BD1AC5D43D611BA6BDB67FB33C498EB3BCBE20A13B54118C3E0826FD3D080D903D81B1513D64E8263E4879263EC61EF43D4505DAB31905283E93748CBE395575BD494BF53C786F2A3E2EB572BDEF13263CD7EEE4BD4CD53E3DB0742E3E1A7DFCBD18DBD73D2ECC26BEF083113D948CB23C24CDFA3CFD2F363DE8C6BA3D4214873D5820E8BDAB08A23D80D5D63C9118823BFF5FDEBDCE3DBFBD840486BA36426DBD574C97BB9B80EBBD423FB1BCBE96303BF094A0BCD73E04BE867731BE7C9FC43CD45F65BBEF65303DBE9B45BD7FC590BD04DC97BD5253233DCEC3913C00B88C3D6FA0333CB019AE3D2AA4723DE3F2BA3D8E340DBDEDA3D63DECAF30BD7A780DBEEB7F803C4268D73D2A0FB93C78CFB8BD099B883CBFF6073D3F9F29BD6E17423EBB04A4BC0153683D3D99F23D55CEAEBDD2E54EBD,'2026-12-03 06:58:55'),
(5,'Tên: Socola Tươi Nama Matcha Nhật Bản. Danh mục: Socola. Thương hiệu: PureChoc Artisans. Giá từ: 195000.00 VND. Nhãn dinh dưỡng: Gluten-Free, Sugar-Free, Vegan. Dị ứng: Không. Thành phần: Bơ cacao, bột matcha Uji, nước cốt dừa, erythritol. Mô tả: Socola Tươi Nama Matcha Nhật Bản được chế biến thủ công từ nguyên liệu tuyển chọn, phù hợp xu hướng ăn uống lành mạnh tại The Sweet Lab.. Calories: 470,0 kcal, Sugar: 4,0g, Protein: 6,0g, Carb: 28,0g, Fiber: 5,0g, Fat: 34,0g','5a0773c4b5e6c4d59465ff97e6887ce2cc694998188c709db15f5fddb4c57ea5',0x7B2C4CBE48A56D3D229B42BD8F6B86BDB73817BD4E5D6C3D86EC143EE6CC963D60F7FE3CBAEF18BD5BDC3C3E444E0BBE8A7D37BEE85116BD1A43A83D09C9AABD044CC73BD2C3F53D59019BBD6E6882BECA98543D3E48E7BCCFAFBCBC977BC03DA8C84FBCA8C9CABDFABFEE3BBC4D823DF074F6BB3ABD48BD702AD33AD190483E5F57123EB765BFBB68CC4E3DC01105BE281BB53BEAEB5BBECE30ED3C8CAB5CBDBA5691BD2837D3BD92ECA4BD30ED51BE5677633D8F7A0BBC7B0DC6BCE25501BC8B955B3CAC41BEBB18F00ABEF68CF23DFA2CD5BD0C6A81BB28FE5DBC87F653BD2FF97F3CB63FE8BC60893E3B28F9A43D7E85FA3BB7BE90BCD4612DBE58781B3D1F4FD5BC3E47AABDB79F7CBD5C1253BD3D4E95BD087D0E3D5A950B3DDEE50BBEE05B2A3D22E5813DFBA6DFBD107D993D17EEF6BD9A51C7BB706B9E3D91900FBE85A8ACBC27BD54BCF828463EA2AA6BBCBC46BCBC8C2FC43DE67F82BD1FE07D3D0C06A73D9811DDBD2EC071BDED621C3E35F7DA3DC87D6F3D103A97BA9489F0BDECA88DBDC0268CBD463C89BC9D66173E08F1313D00BFF93DBDFF923CE0C5B83AE7651EBE4D95E43D423F813D3EA98FBC47399F3D0ADA143EE74512BEEA0D0F3D143AADBC701D23BEDE2609BEBE51993D28489D3DD4184EBDE007083ABC4D513DED9C96BD944B01BE4A5D35BD0013CFBD522D90BC1FBA5DBD2E9F173E253A0D0BE4D3EC3DAEA9DBBC56C1CD3C8CCBEABDA1B57A3CF838C1BC906018BE5808EABD907269BDFCC338BD001A8EBC86EF3DBD57909FBDB3D81D3D1DA0973DECD2133BD27B863DD89D13BDE4617C3D20AE3F3DBD58FCBD66FF45BDCC1C373D05D68B3D0066EDB728863DBD977141BECFA383BD2490B63ACCB7283D72CE1D3E304261BB6D6F0CBD563A46BCCBB50DBED8DD49BC4DDB2E3D4F1207BD363B93BD10C9023E4C7ED63D3BC96CBC930CB63DE7E92E3CE0023E3DCF76D73C1F2B143DC0CA63BC93C3303E47B6433C354616BE8549063DBBDC7CBE6AB9D53CEA3D413E65770FBEA599FDBB9CB1473DBEB8BB3C0481273C5D454C3D87A774BD7C2DE03B9033F9BC9EF1F3BD92F0E43C0BAB0BBD24CE803C5801943D1620BDBD5099F73BBA238FBDF3B58ABCA304853C7DC213BD94955ABC91A3263EE64C29BC36BD10BDBC98F23CCEBDC93DF880113D1DD3A33CAC5608BDAEF053BD2348083E4AC17ABC73338CBD3411A53D8650E3BC65253EBD01B9563DEEDE213D247D7D3B9A9C2DBD9E03F68A8F0BEC3C3901703D5C8C1EBEE4C4903DE85C3F3D00E3B5BDB8574CBD1DAD2EBC0A8E563E1CC4423D65319F3D6409C6BD5C993F3EA377E9BDA4B804BECD4BEA3D60B9CA3D811AB83D650B0BBD269A963C710F44BDC117BE3DF30D7F3DB86E88BDDAAA70BDB6547C3DEEF8A13DF48915BC32459D3C52FF58BC8AC15D3D710257BEAC81A2BDEE3DCD3D5AA6FF3DE2C31ABEA787393E708DE43C4994A7BD47AC263D643B61BDE8D75B3CFA8070BB7052723D9A999DBDFB6A08BE8206B2BCF13A1ABE68FFC4BD49FC9ABD1333893E10ABC03D0A2B3BBC64050EBD745EA63D446BAC3D17B2B83D0247E0BB468461BE8CD9B8BDA9E41B3D7C9A023EA2B190BD21DA1E3DD98B573E1090893D63188CBD743AA83DF9B7AF3DFCEFFFBC3CD8D2BC062E21BE8B99973BD2765A3D1533CABDFD4B3CBD3C3269BD749C273E8EB0C53DADF8C03DA4BFEFBD1CBFD8BD3697CEBC1B4E843D526248BD6052403DD701D1BD9883CC3C0DFE553E09F0D33D76CAA03D19BE113D917FC73D69A4E23DDCB3FB3D2EDED8B3C2FA2B3E8D4BA8BEF7B9E4BD463CD03D55EAFB3DD88AEEBCBE1541BDDD3830BEEAB62E3D0C84363E675FAEBDB072083EC95A22BEF3CCDE3CC67EE0BB2CFCF83C0BEAA43D2E66F23D80D0EDB8C80CABBDFECC43BCEAA3873C8425C83AE6D21BBE2907A3BD56F6283DD4A980BD38B69E3BCEF4C2BD97C7233DC0DE8439180AAFBC8CA896BDC9B850BE00850E3DACD8B33DCA70003DD0A100BCE40089BD6D97F9BCCA15823D0779D6BC7CADE83DEA8D943CA74FA23D2CD036BB667A9B3CBCD23FBDF628573DD46439BDFEED11BE00BA923BAC75F63DB0F0083ABD3D75BD02A9033D26FD293CE88F33BD583B003EFE816F3D5FAD0B3ED230953D6D6599BD57A17CBD,'2026-12-03 06:58:55'),
(6,'Tên: Socola Tươi Nama Hạt Phỉ Rang. Danh mục: Socola. Thương hiệu: PureChoc Artisans. Giá từ: 210000.00 VND. Nhãn dinh dưỡng: Gluten-Free, Vegan. Dị ứng: TREE_NUT. Thành phần: Socola đen 72%, bơ hạt phỉ rang, nước cốt dừa. Mô tả: Socola Tươi Nama Hạt Phỉ Rang được chế biến thủ công từ nguyên liệu tuyển chọn, phù hợp xu hướng ăn uống lành mạnh tại The Sweet Lab.. Calories: 530,0 kcal, Sugar: 14,0g, Protein: 7,8g, Carb: 30,0g, Fiber: 7,2g, Fat: 40,0g','6a93b05cb859845766706882d59c712f167bf9dbee86b597862d9c53aaae7f1b',0x878B04BE661E233D98463ABD3B361A3C49C1733CD353D43BDC7E283E2C13D53D20EE0A3DA75D71BD20E9813E9DC7FFBDF63144BE916EEBBDCCF6D93B9AC2BCBD8C90E3BC5494E93D1FCE8FBD260A53BE309215BD38139FBB560D6A3CCB41513D18F5193D6A70ECBD06C2CFBC77A1343D9695F1BBA9A845BD94C5043C8CA36E3E7715213E1A2FA1BC9F689D3D85C5E8BCF848833BB95D59BE5E13943D54689F3C543FE0BB2FC112BDAFB6BABD8DB21BBE5D61333D68210C3C46675BBDFCA258BCB86406BD78BEFE3C144BE7BDF675DF3D327029BD6453AB3B556391BD94296E3B8784BDBBACB014BD33A711BD2F3CBC3D30AF07BC8B4F9FBC7EB619BED8534BBC377D143D4A8E073D09864D3CCFA349BD18B00FBEF16D8DBD0CBACE3D9AFC45BDF3A9E7BBAC19A9BCCD1DA5BD022D933D516274BDF62FCCBBB449A43D5732C4BD6EAC08BCED90853DAA72193E506685BCB84316BDB844E83DD45506BEDC6CDE3D2C1B023BD101C8BDC0894E3A2B37043E92F6423D9E336E3C7ABCDDBB84285EBD67D679BD4C9ED8BD1E101DBE3526D03D219604BCDAF6AC3D18825E3DDC7DCCBD12793ABEFAE5D33DD9E093BC7281DFBC3027EA3DDD55043E83BF0ABED2E703BD91B5BCBD2E3B04BEE264DDBDD04AF93C88B9343D573FACBC66DE933B389C6F3C952A2ABDB0689FBD4D239DBDFA6EB6BDEC61D6BD4767F3BD939CFF3DF002110B71FE963DF874063EA389ED3DFB794DBD04598C3C5CE481BC9134F1BDE52C17BE5A4989BD3AFA01BDAE19D5BD2432EABC4E8FD7BDFF09503D24C12D3DB1CA3D3D3085813C9FC6A1BDFB04853DE6F7283D9A01F0BDBA1D5ABDFE08E5BC52FEAE3C72798F3DA5EF31BDCD850DBE02612FBD5AB08EBDA245823D3B4A233E2628A63C41217BBD6C2371BD6615D1BD3AABBDBD50ED9C3B66BB4BBC9D509DBDDD410A3EAE490C3EF7E4933BDBAD143EF2B0A53D0618753D0C80CCBC878EBA3D427457BD1BF2203EA452663D94C052BEB12F143D4DBC38BE04CA0F3D36FC253E3504E2BD7571D13C608F683D5BDD9B3C963B823CE39E093EB46CCCBCD4B892BCF752B4BD449C99BD1E29A7BB4B9899BDDF17023D9EE56F3DD43667BDAAE11F3C3C3AB0BD7C29793AB487F43B87F253BDA094DF398C8ED73D28AB1FBD2A016A3CF4948FBB3720573D80712A3D0443CB3B3CEFC2BC2CBEE93BFD68C43D583685BC927607BDB3B00A3D7E8019BD301A423DC8EBF63C8305A83D8D8459BCB7E6E2BD4127038BEAADD3BBA5D5733DCCC5EBBD62892A3DB3D428BC00B8BFBD0D6A313DB892593BBA84343EF8E5FC3C469F9B3B88798EBD663F073EBAAEF2BD17485ABDE9446F3E4E10573DFEE90E3ED84EAABAED7BCFBB568E6EBDFFE6413DB84E023E73E8FC3C90F88B39F39AAE3B57E0D23D8B583C3DA279C03C6A9753BCA61E4F3D9E9071BE3A918BBD70BB9F3D556B3D3D498E14BE606A493E7877D73BE68C4A3C16CF843D6A903ABD65668BBDEED7A53CA23D5E3C8A4629BD0B3100BEE2D491BAF591E8BDBC96ECBD63E5FEBC184A913E4457DC3D7275FABCA39BBBBB9084883D0397BF3D64A8F6BBE4A0FE3C11DF6FBEE25708BE19D9293D8814F53D74580B3B32C8203DF71C363E9203AE3BEB138ABDACB63D3D706C4C3D9E3856BDDBB549BC260CFFBD1FFAE4BC4805A83BE82394BD8E49ABBCE68529BDAD1AD33D37E20A3E18001E3B383AFBBD8CAEE9BDD5D33FBDEC57493DE0E547BD387215BD95C6863CADCE293DAC1D543E91F2AE3D6892B5BBFB0FCD3DDA9F0F3E204B383E7382163E3E4ADAB3D9D94D3EEED27DBEBD32C9BDA31C3E3D0C4FFC3DDDE490BDA3EF45BC7CD10DBEA4832E3C9B25253E049C09BE6472FF3D369943BEB7F5CB3CB40993BC9ECB403DBCA54A3CF61E173ED5F7873CA58208BEA5F1D03DB6FFC83CF4AD9BBB5F49DEBD9E073CBDFD3309BD686E21BD47023ABC10D3D7BDD43DCCBC92779CBC365343BDB1AD18BE982537BE7209A5BB2772B03CAC5D02BDA68DBCBCAA0A64BD32DE5DBD47676B3D2091CBBCB0FEA23D9423693B7D265A3D9B222A3C4A1CDA3DF6753EBDDAC8DC3D104B73BA9E4404BE4CF2003B0781B33D8A5A0A3D64A6D0BDEF312E3D32F53B3D2478E63BB22A163E87BE52BC30C83A3CB60AED3CDFD10CBE103AA8BD,'2026-12-03 06:58:55'),
(7,'Tên: Socola Hạnh Nhân Rang Mật Ong. Danh mục: Socola. Thương hiệu: The Sweet Lab Signature. Giá từ: 145000.00 VND. Nhãn dinh dưỡng: Gluten-Free, High-Fiber. Dị ứng: TREE_NUT. Thành phần: Hạnh nhân Mỹ rang giòn, socola đen 70%, mật ong hoa cà phê. Mô tả: Socola Hạnh Nhân Rang Mật Ong được chế biến thủ công từ nguyên liệu tuyển chọn, phù hợp xu hướng ăn uống lành mạnh tại The Sweet Lab.. Calories: 550,0 kcal, Sugar: 16,0g, Protein: 11,2g, Carb: 32,0g, Fiber: 9,0g, Fat: 41,0g','dd3d782b26288b7e93dd988ae4490c9e5f0c39a2e3f8499c120e0a5fd33cd3b0',0xB521DBBD18DBC73CD63538BCC761723CE347003C6F7D0EBD1C1D333EA2F61F3E5275FF3CBB50FBBC57AF783ECB83BABD09F90BBE445F68BD87D0383CEE2616BE0E8027BDB6EC8F3B8222CCBD58753CBE3EEF2B3C069CF7BCF65B2B3CCE48BABCF22CB43D446929BE91D13F3C5C14BA3CE0A8AFBBED5623BD9F5280BCB5CE583EEFAA183E580EBE3AE3A1923DAE73B9BC5D36BB3CD70283BE5D20B83D5FF2483C80525ABAA555BEBD4E253DBD16A819BEA1F8233D0CEF0ABC0CD258BD7BDF03BD48E76ABC83D5933DFAA50EBEE8F2613DE11D953CC5EC0B3DA46D083DF0640BBD3A61AEBCFE7826BD9F971BBD7746CC3D70FB13BDDC81BF3CD7123CBE6CFDA5BDFEF0323DE02C36393B6203BCAC5334BD844888BD371393BDE8F55C3D13C26EBDD4AEDFBC6756243CA94296BDC184793DCCBE17BDC8F8613C20E29A3D66CEF9BD20A43D3D395CB93DBB4E303E0B16013D57528EBD3B10A23D43BEC3BDF59E263E788C903C7C6416BEA0D22DBB180B5C3C7E7136BC688EB53DFA7402BED0F81BBD395125BD5847BEBD9EE6CFBD77C7F43D0E3A06BD5DAF8B3D0311CA3DEA697DBDCED45ABEC22A8A3DCC0099BD717B8ABCDFDF0B3EA4190F3DD6FD20BE772099BBDEF4B2BD425310BDDA06A7BDE6B4453DD80A873D8C5A38BD615157BDC62E67BC556D2C3B22DE14BD727F0EBDA4ECCBBC740CADBDADD766BD74CBE53D2D5F0A0BE647E83CD945CC3D24ABDD3DE0CDEABD760ACA3A6AC19EBDFC8625BEA09AFFBD7A99F63C65B6AABD5A8D14BE28DF22BD1C8FF3BD66C4FA3CDEE4023C76C005BC97A3563D49A2C1BD5E639D3DD4BABA3DF66F47BEEEE9ADBC7B31AABC517E0B3D82D3033E6DFDBABDDBD5A4BDC5413EBD7A2907BDE442183D6695673E81A654BDBCF6F1BC6CA3D5BC29F00EBEC87430BD2025B9BD402FCD39A8C1ACBD4E7BDE3DB497193E6F03123DDF4E353E171AB53DD9F45D3D4AE1C03C4F894E3CDF2CE4BCAFF73A3ECD06073DEE2042BE616C9F3D02D12BBE9B7DB73C8331763D4C23C0BD4920983DA220BE3C36A7963C92A5603D6839A13DCBF43EBD6FE20BBDF7D8ADBDC8D6A3BD42DD523D79380ABE716920BD2C27E0BA8061C1B96577B4BD343E95BDBA49523C5C7C293C0BDDE6BC8F2D10BD56BB9B3DA6687C3DA19FD4BC960E8D3BABACCABB98262E3DE40484BBE7F21BBDCC3D42BDE1A4A23DFFA56EBD6CF31ABBE22F273D7C8BC8BB24E90E3D8A99C43D2A40CF3CD65A073DEC13E3BD0A6C008BB8E1863C25169B3D149FD4BD52D0C33D414C413DB00840BC863A143D0618363C0611B53DB4AD1B3D46A2EE3DD128B7BC901E763DD605DDBD6CA6FCBCF6E94E3E0078C33BD5D23E3E3E85A3BC777FE6BB1B319FBD2B25213E66EAA13DF488443BE07F00BC7BDDE33C00DDE63DDAC20CBD415233BC2BEB153CCEA1C63CC11276BE515294BDBB04023D8E01CC3D691A13BE331F433E248237BD29BF9CBD204AD33D59C04CBDB5E7093D71ACAC3CC69B5B3D1CC162BD28EF5CBD20B71DBD5CE3FCBD442AE0BD9420EEBB0F9D723E798DE73DC9F15A3D80DD40BDF33E2C3D73F30D3EEE3FB23C2A09B43CA0BA55BE7678EFBD21AB50BCF8DCD43D92DAFC3C32E745BD928F153EADD44CBD82C4CDBD938B2BBCD15BB73DD66798BD1283DA3BDF2FC5BDBFA3F93CB3EE703C491510BD7980E5BC4B92A3BDB787893D84B3133D4A040DBD10A39CBDE80029BD6C6BA6BD17B8CD3D103121BDFAB1CABC11B7113D0C7B723D1BDF1D3EE808053D9AEEFE3CDCD9F53D457FE13DF2E3213ECE822B3EA34CDAB3ACC0C63DC95C82BED9F42DBE3C5499BB3B51153EC0133CBD98699A3A808398BD1858AA39185B283EACBAD4BDC9F8533ECE7079BE0A6E08BCF84D9BBD198F41BD7CC753BCA46E4E3E479F92BC3E2A6FBDF62FC43DC06B40BC57D251BD00468CB9529194BB4AA15DBD577CD8BC0B77803DFEE0C9BDFC8E10BCF8F80D3D3F487FBCEAC6AABDC02BB8BD6CEA4F3B66EF4B3D8B0F6ABC093E923C195797BCD35A6B3D880D503D78459FBD88593F3D267098BB965C1E3D48611BBD4760B03DF53490BD400F9E3DB9AE55BC726FAABD59BCC5BC7555BC3D3459AB3B4A76AEBDA014823C92608C3C0157F5BB9C32EB3DB848FCBAFE22B73DB4C4BABB057CD1BD2F5FF8BC,'2026-12-03 06:58:55'),
(8,'Tên: Socola Keto La Hán Quả 75%. Danh mục: Socola. Thương hiệu: KetoFlora. Giá từ: 155000.00 VND. Nhãn dinh dưỡng: Gluten-Free, Sugar-Free, Vegan, High-Fiber, Keto. Dị ứng: Không. Thành phần: Cacao khối, bơ cacao, chiết xuất La Hán Quả, chất xơ inulin. Mô tả: Socola Keto La Hán Quả 75% được chế biến thủ công từ nguyên liệu tuyển chọn, phù hợp xu hướng ăn uống lành mạnh tại The Sweet Lab.. Calories: 510,0 kcal, Sugar: 1,0g, Protein: 9,0g, Carb: 18,0g, Fiber: 15,0g, Fat: 43,0g','8b9a2eef80654d62daf9df3ba2bed2175ce9379ae8208dcdfeb9b1759f249808',0x90FA9EBC505506BC02CA5BBDE435B0BCB76E9FBDBF56313C7C133E3ECA0DE73D88CC6B3B106568BAB3A43A3E30753FBE5A156BBE8E6DE3BD2C3D923D7E4414BE708EFB3D2466A93D6A7AC3BD3F2210BEDE286C3D95601BBE6F2B673D36F71B3E6511093DE04E1BBDC745573D4F304D3D450BD7BD9D4FF8BD7DEFCEBD20304D3E4089A13D3C87A6BDFDAFE23D1C41D9BDBA5A41BBABCC97BEE8A7CB3C315B91BDB5B1B6BD7D71E6BDB59593BDACC7E3BD8DF6B53DEBEF0E3D8490C3BD25FED33D3B08673DC087ACBC1E9335BE451AAABBACCE153DF8828A3DF8E7843D01DF46BDE4BCA2BD124C1B3D76A5A73C2321113E3D5A60BD3128243DED85F9BD6343373D2FCE843DA214CDBD4E0FF8BC41B304BE9B4159BEF0621EBCFE3C773D2C8713BED35CAD3DE0A0D9B960A931BD9F1F9D3DAC384BBDC396653DD3DC3B3D6807D4BD6070203E0C83EC3DEBCBF83DE4FE8C3D958EE73BFEB37C3B63B471BDE6A7BA3D5DB00B3DB520A8BDA8CC173DD1B31E3E6E2B00BD167B0D3B990EA5BD73E583BD990233BD4D4EF9BDCA349EBD18983B3D6BD7D9BBEC9C1BBB4E31F33D0D0DF2BC32E616BEFAD9853D49325E3B9C7D5FBC884B283EDA1C163E044E3FBEEEF960BC7DAD12BEDC4C41BD829968BD4F8CC5BC228FE03D021A68BD86BD023E6715E5BCC4B09EBD1E6F07BD51F7D93D023948BDC059CABDCDC0D7BD05FBC53DED8DE90A6B7D043D1F492ABD0DC9F83D054A05BE88CFB53B8667E4BD65A62ABE5E582BBEE0F02D3D179A2ABE164E6ABE5A656ABD00EC47BD4240D13D9447C33D2C31F2BB8ADB37BD7E4096BD054D073E78483D3D90B205BE4880E1BA19F5A3BC9CD5E73DAC8E653D0F9685BDC76105BE625163BD386BE9BDFD508B3DC8A0943D9C56003DAE0FEBBCD563A2BD515D52BED0A5F9BC58888D3DF0843F3DA9C333BE8B97383E82078A3D1365C0BCFF8BFB3D325E68BC714CCCBC3DF1A4BBED84083DBA45F0BCD6C65C3E005DA03DB6CC5CBE126D36BD7A6F56BEAEE5503C1CF2BD3D6EEE103D8077D53C4F3B193DF39C363D328C73BDEC9DBEBC78491B3B39A3573D0F331FBEA0C3D7BDA4FC723D1D0117BE703E033A2326273D357135BBB86CC6BD827E9FBDC692033E0E4DECBC7459DCBC9FF0683C2F91313D6988353DD1828DBD9F30CD3DBCAE063E35C8DBBC72DDCF3C5F65B6BCDA60733C3E7E1E3E5A4721BD202C92BB3850553D067D503D293FA3BC0BA1C33C3A45A73D39B72E3D4E0729BE4D8CE08A4D81013EF4D1BC3DD477FA3C2CFC363E8675AFBCDE4AACBCB6A0CFBCF04440BD2173493EFDA821BBEFDFE9BCBF02A5BDF5E4253E5D18E4BD456AC5BD4041683E5F309FBD0D6E0D3EFF659ABD0012F0B92F0F99BD2735903DFB258D3C7AC41D3D8874323DC2B81EBC1DED4B3DCC46643DE859CA3C9E0DAFBDF624303D209983BE188C34BD39E601BD8C7CE13DF60A0CBE4E20B03D00448A3CF0C203BC81EDCF3D55C5E1BDF804223D25A4A8BC8D59C13B1075953C3F8ACEBD4A24663D2D5B78BE7F820CBDE4A989BC0D7A823E58B1CE3DD95158BDAE7E173DDA24133C066B9A3D7205563C2187B83D8A5549BEF67C8ABDF74E8B3DCA52A43D24F4B03D6735D6BD208D5C3EA412D9BA205ADABD6855E13C7637B83D91D2353D59C02D3D8EC215BE50E80F3DC9FAF73D307F7CBDAA7915BD518613BDA674E83DDC2FC33D3147BB3DFB608ABC68B67EBD98D5F9BD38E6203DEA4FA9BDAEF98F3B4448863CDAE073BC0727433EF54F8D3D226A943DAFCCC33D1766973D51DD3A3EEABB243E827ED9B3FE835A3EB4029DBE35670EBE4F6F253ECA23573EA4F52D392056F7B906B5E8BD0952883D0D57393D6970B4BD899E463E80B06DBE8068DD3D0C2A03BEC852DFBC62EA2DBC62EC2C3E1078883D084460BD1820F83C224171BD026603BD5069EABDD4BFF53B14B332BD43EDB5BC9D6B1F3DF6380EBEBA5AD7BC142703BE750496BC09F99FBD723127BEB97105BDB145A53D48A85FBDB314A53DD9D0BCBD48780A3D6DAD963D4A9512BEDC2D7D3DED27CABC34B9B6BC745E8A3C7014A93D0E76DC3BD00C483DB8DD9CBC8652A2BD9C57913DFB7B3D3D63EBBA3CCC711BBDB7A1BE3D8C2A603DCE20A4BB72F4B73DFA6BBDBDE0C1BC3DFC337E3D24337FBD6491EBBB,'2026-12-03 06:58:56'),
(9,'Tên: Socola Đen Muối Biển Cam Thảo. Danh mục: Socola. Thương hiệu: Cacaovita. Giá từ: 130000.00 VND. Nhãn dinh dưỡng: Gluten-Free, Vegan. Dị ứng: Không. Thành phần: Cacao 72%, muối biển Tuyết Diêm, vỏ cam sấy dẻo. Mô tả: Socola Đen Muối Biển Cam Thảo được chế biến thủ công từ nguyên liệu tuyển chọn, phù hợp xu hướng ăn uống lành mạnh tại The Sweet Lab.. Calories: 535,0 kcal, Sugar: 20,0g, Protein: 8,0g, Carb: 40,0g, Fiber: 10,5g, Fat: 36,0g','e4dca5764d09998f9f91b0499e99b0da34659b1812bba2012bedf89d0e42b604',0x2B2AF2BD8D1671BCDBE05EBDBD7963BDA111843DD13F39BDE897483EA0D53A3E49258E3DF6E1A3BD76BE7D3EDFDE5DBEC56F74BE978559BD7280B33D2DA7BEBD268E2EBC28E40A3E75C4FDBDCBDC0BBE638E75BD616818BD74D424BCBB32003EE328563CC80FBCBD60224D3D0CBDB83D62FE133D6A3C12BC21D490BC0D58483E0C36253E3B947A3CB394DD3CC53DADBD21593F3DA59E98BE1122003D5CB6943C18FCD9BD2819CFBCF3E224BE0BD8F9BD1A306B3D883C043D34EE973D27991F3D4575FA3CEBDDA2BCCDFE2DBE60EC0F3E6ECF9FBD9EB47F3DF3D810BD028F06BD80D46BBDE91A6D3B514480BC2AA8A83DC2A8CCBCD6D546BC779183BD0C523A3CEC852D3CC4266DBDD64DC53CC063F6BC302829BEB77016BC3F1EAD3D6850E2BD1886E23A9E608BBD5CFD18BE5A3C0E3EC03318BD7D02293D84E83A3D8C6C12BEFF19D23DE7F40C3D6CB8203E786F03BDF740F43C88BA883D1E089DBC2108743D3416E13C42E0FCBDCE78DABCF9DD5D3E799DF03BC0F5043D71A186BDF84E75BDB438F5BB0A34E9BD62D214BECC01B13DA22944BB6D2E1E3E4861683DF0E347BD32E3C5BD0F5E183E905C373DF7D9653D77210B3E5672B93D86A399BDC0552C3DEF61B3BD727EBFBD389C06BDAEAD803DC023ECBC1BEE81BD66CD5C3C229B90BC7E16D3BCBAA404BECCD308BE4E4DC2BD1D1FADBDA4A20CBE83ED873E6B280F0B503A583DBA84553D4443B83DEBBD54BD97737D3C103B18BDF7CD31BE7B4CACBDD65CF2BD9CEF5CBDF69B69BCB8C6DEBDA895E1BD9A03AC3DD7B7353D7801853C597A223D926D4ABEDFB72C3E3068083D8564A2BDBFA9C8BDB47C7E3C8FC7DE3DABA1EE3D7AE592BBDA3507BE6AB8A1BD28A5A8BD9683513D3F42C73D8680013C56B1C8BD169025BDEC7845BE5A0005BEF9A74D3DAB77923D1B21B4BD6FBD2E3E54B6243E4557C83CCCA2EF3D522D8B3C061D4D3D9AF503BC5188B73D3D26A2BD25D5233E0DCDFB3C067E7FBEE067B8BC7F508FBE1E85993CCB86203EDEB323BEC34F973C8FA17E3D9CFBB6BD2CF0C0BD9FA3183E783AE9BDF40FCA3CC2CDA5BD24AFBFBD165B843D1B909BBD607A953D29D22D3E940F8FBDD76BBEBD089982BD3C839C3CAA4F98BD7579A7BCBF18A3BCF32EA23D8DB797BD36A3FD3CA2FA513D4967A93DD471853D4F1E75BD4CC5D63D352598BC43F6253EDB766B3CDAAD993B7AEC4DBD42EBBF3D2C6E53BD2D45C13DACFE1B3E0E735CBD234FF4BD8D9AF88AC1F29C3DDA36D03DE7F9F5BD8407F83DAB0CD2BD52A591BD0EE53C3D6E4E873DB844163E264AAE3C18291BBC96382CBE250F003E6E7CA3BD5FED31BDFC35973EDAE8363BF2DF7D3D078607BDA4E39FBCB46E023D5091B23C4F05303EA042CCBC7C5A403D142F3D3D88E5B73DCC30BA3B7A56C83D41E000BD9D6E433C88044EBE514E38BD5B009E3D88FFAA3DA2FA1DBEE2AB543EA6329E3C42349ABD8498AF3D89626FBD1DFC82BC45CFA1BDDA9F833D8AE49DBD063A81BD6ADB723C583337BEF1D3CEBD82815CBD5E0BAE3EAF4CBB3D22D212BE5876573D9C7ACC3DB201C93D50EBB13C642D893C950D92BEA48F09BE53F42F3D88AED43D243384BD19F115BE4201623E7AF7BB3D22989ABD39869E3DDDAD213E31E41ABDF694B13DD8442CBE25586F3BE21770BD5AF2EDBDCA47B23C492910BDAF61693DAEABCF3D03759C3D44D006BEBF1E11BE7FA388BDADBEB83D7672C5BD8FC8E5BB58A883BC63D4EABBE006643E8171A13D6AC5B93D7AF94C3D67652C3EE619903D9185133E128AD9B3AD0AE03D41CAC7BE814606BE1092DE3C271F4D3E09D577BCB9DBACBDDC2EC9BD21936B3DC50F0D3EBC09CCBD3297A83DDF0843BEDC51A13DBA394DBD39E2A03DCA550FBC1A0DB73DD4C9D93C362406BE711D1E3CFD84E6BCAE5FADBD9646B8BD0FE261BB58560CBCF7590BBEB5AD60BDD3822FBE2F1ACABC85AF9ABC8CA4D6BD4EB270BD81F112BEB6176D3DC43499BB26194E3C206DD7BA888FE7BCBD09C8BDC7C7223EE20FFABC9E611D3C5C1C0A3DD6435D3DF564923BEC141B3E456262BC7CE1BE3DB6567B3C74FFC9BD80FBE3BC2EA90B3ECF1D033D7A171ABE43F2783DA53C403D8E1D23BDF21E183EC7383FBD38B5A63D130F273E6FAF29BEC67E3CBE,'2026-12-03 06:58:56'),
(10,'Tên: Socola Hạt Chia & Việt Quất Sấy. Danh mục: Socola. Thương hiệu: The Sweet Lab Signature. Giá từ: 127000.00 VND. Nhãn dinh dưỡng: Gluten-Free, Organic, Vegan, High-Fiber. Dị ứng: Không. Thành phần: Socola đen 70%, hạt chia hữu cơ, việt quất sấy lạnh. Mô tả: Socola Hạt Chia & Việt Quất Sấy được chế biến thủ công từ nguyên liệu tuyển chọn, phù hợp xu hướng ăn uống lành mạnh tại The Sweet Lab.. Calories: 520,0 kcal, Sugar: 17,0g, Protein: 9,5g, Carb: 38,0g, Fiber: 12,0g, Fat: 35,0g','5090d729fb19bc0b6823bc03176f4cfa44e73fa11a11ddd8f2520cbce0a19ea7',0x190CFEBDA42A0E3BFF756CBD604837BCE49CD43CE451823CFD45373EE4AE233E5E31903D401700BD2299A93ED0510ABE8EFA15BEBCF237BD2E210E3D4BEB87BD1125DBBC123D5EBCDC3B9FBDBC7768BE31810ABD3A0806BDF912D33DCBF2003EF1E0753D0630F8BDA0114ABD68C3E53DC01243BA82E287BBEE1D21BCEE46983E502F283E54162D3B234BC23D7C0077BD2612943D767266BEA081BE3D629F71BCB64D31BD8416D9BD80B87DBDCF0807BED8808C3D801F30B85664ACBDCC2B263D9C332D3AA4504D3D6125B8BDF8ED903D79B923BD4F25083D80F05DBDF293863B28F7953C9F5914BD6EA476BDE9601C3EE8BF1CBD36C97D3C4EEF11BE6801A0BC0081A1BC0199E53C2A368EBD3789C1BD192E27BE488C3BBDEAD1C43D623315BE936437BDE481D0BC9A82B1BD0894C63D102CB9BC629ECBBB04B23C3D5CF4B8BD9D46A7BD5933DE3CC8F24C3EF510D93CAA295CBDE27CED3D72B0C6BDFC64C63D14FDFDBCAF4D20BE60C123BDF246A93DC184773DB53E8D3C6A3316BD7056D5BCA64980BD840ED0BD3673C8BD339B143E2A66653C0894323D1D4475BCDA77DEBD1ED021BEAC730A3EF9B7953DDE9C03BDB41EE83DB67CB13D2EB12FBE17768EBCE402A1BD96A1A9BD095E03BEBB24AD3DA7A67B3D3E40E73BCE8E263C4A9A22BDA7AA03BD6D8391BD38B5A6BD60939EBD7D0100BEE7EFEBBD8FA23C3DBD64F50A564D0B3E277EFA3D61C11C3E93DCE6BD0029DCBC462688BC9520E1BD60630CBE86A525BD0B1E10BD0B6407BE5F8FA1BC5321E8BD1350613D4AB6313D0494C8BC5E8E303C808F5ABDAE6F833D878E583D9DC3F6BD7A6982BC90EAA43C7DC31E3D3E0A433E28A25EBD616DFBBDE85D4BBDDCF4DBBC225A6C3DA02D153E681FE9BAF26801BD50D5E7BD968354BEABE3D1BDE3262DBDDA8C9B3CED6EAFBD684C5A3ED53F843E3E76EE3C77EFF93D6BFE9B3D033D923DCBB0093D26E4283DEF3371BDBDDB2A3E5DFC713C88D573BE83EC943CA96C6FBE6843693D9F80453ED4AAF0BDA3BCA33D8BFA863DB8DFA13C76277DBA14D0913D4E6ABABD7446163B9C2F1EBEC2A533BDD82C633DE19BE3BDF610913CC2A84C3C438828BD508BB8BCFC9686BD3CA16E3BB8CD41BAB1EC57BC51778BBD5A23BD3D8C0D08BCB94F8E3D236F03BD9B9B6D3DD4968C3D7E196BBC7335713C185790BDA5928E3D461A86BC84C387BD0461833CA8D5C0BBCACA7DBD82C14A3D38B9923DF3D7813C5CA83DBE8E53D98ABDA1CBBB99868E3DAF1E1BBE5C50BA3D372D66BC7DDD12BD8D638C3DB07C3EBAEC4A6B3EE4967F3D2C527D3DAC455FBD3EA2F23D886FF1BD879FA5BD0C60743EC0DBD43DBCDF3A3E8C93E53C85DF93BB61CB10BEA82B9C3D512C033E657C66BD06E070BBEB44533D5BA1A43DF9A9E4BCC8AD513D587C51BA9CD141BB11A887BEAF9FDABD8E45953D6B5AAC3D304121BE254F303EA0539EBDD2383BBD80AB0B3E3D07ABBD65925CBDF738A03C1C91653D387773BD2AB017BE866B57BDE63249BE5A6B0BBE9E1F0BBC7D7D9B3E1870043DDA48EDBC8AB0AA3C2723C4BB1408E63DFCDF38BCF4A7E63D844986BE9AB20BBE321BB63DB097113ED217D6BC6527383DA1B2063E34BB3F3DC13B99BD0612643DA401B33D5273A6BD4EAC8B3C002914BEF35BAD3C764D113D6F6F17BD657FCBBC161EC5BD34B9A23C9145E43D50C6683CF7F2ECBD7E6FC4BD9684D5BD0629AB3D059B3BBDAFCF2FBD4E78E93B428B553DACCE223EA78A063E9984DD3C83E9E43DECD2043E0A40333ECB874D3E5001D9B379C8523E9AAB9BBE39889BBD54A6243DCE95E13D1D9A98BDCDFAB53C6007E3BD622EDF3C188C1B3E9EA1DEBDFDC6143EFA4188BE56653B3C27728EBDD5361B3DACE4613CFE8E253E3ADDDE3C06AF19BEEDB7B43CDD89D33DDF19B53C7A9032BEF838E1BD565621BD8ABB5ABD35DF7A3D040D29BE506A0E3D9225CB3CF6130DBD610ED2BD120670BE069B913D25B9613C2C14CEBA528452BD33FB1E3D64BF8D3C3782943DD580FDBCB8E54CBD1A0629BB1299EC3DCC5460BC27C7BF3D07414ABD2D77523D3668EDBCA0DF91BDBC393A3DF71AA03D30AA113D2EA70DBE9603BE3D366D703D8A7EA6BCEBFE2F3EF63BB7BCAA66433D08AC553CF39F5BBD0450B3BD,'2026-12-03 06:58:56'),
(11,'Tên: Socola Tươi Nama Cà Phê Arabica. Danh mục: Socola. Thương hiệu: PureChoc Artisans. Giá từ: 162000.00 VND. Nhãn dinh dưỡng: Gluten-Free, Vegan. Dị ứng: Không. Thành phần: Socola đen, cà phê Arabica Cầu Đất, kem dừa hữu cơ. Mô tả: Socola Tươi Nama Cà Phê Arabica được chế biến thủ công từ nguyên liệu tuyển chọn, phù hợp xu hướng ăn uống lành mạnh tại The Sweet Lab.. Calories: 485,0 kcal, Sugar: 15,0g, Protein: 5,8g, Carb: 32,0g, Fiber: 6,0g, Fat: 35,0g','ea921bb1fe21d610e35229447c303f09570f37d70546a9dab9ad45becaf60633',0x21DDFBBDA852BDBB96E087BDB30B3FBD45E8D4BD180871BB6169213E443016BCB057A23DB1FD4EBD099F7C3E16E422BE6EDADABDD8CE9FBD3AF2883D81AEA7BDD6DC02BD737EF63D41FD9ABD717A55BE5060AFBA8FD3EE3C7EDE2C3D463BC03DDEDEA53D1766C4BDCF55AFBC1655A43DBF7BDE3C0D0C673C8F84763C78FC8A3EB3B31F3E7670DDBBBB00103E1BFBADBC18D7A3BC51F052BEA8C39A3D9005B63D0DA450BD4A11C2BDB553F7BCD20A2ABEECD6223D80963CB9BAF4303C03CDE13CABDA6C3D0D670B3D965B56BEC9F06D3D5298A7BD50E7953B6E0E30BDE98DD7BD1C2C613DACE950BCFEFE7CBD54DECB3D707D7CBDE67AB93C2FAB37BEEC3DC13D1F0949BD4F42B43B529F993D48B4AEBDE4D845BEDEC2B4BD343C433DFD086ABD0D01DCBB63CC8D3DDAD6F3BD3E35033D63DEC2BDCE51C6BC93C8A8BC0A14B0BD8D5168BC46AC9A3D9856083EE0C996BDD2CE12BD4EDD9D3CAA969FBD41BB0A3DD96E4BBC03A0DCBDCCE85BBDB4D6FE3D9B4CEF3D5C1A4C3D612D98BBD044CEBDF65A4BBDC04A51BDFAFC2CBE53767E3DD08ED4BC70C73C3D5CD5953DEC89C03B4ECF20BEC89DC73D4A6758BC0704573DC102763DD54BF33CDD0DD7BDB33802BDF55D94BD3E6721BE549217BD25E0B03DDEEE10BC265FFEBDD82C183DA49BC4BCEF0D0CBEE987BABD432F82BC9204ADBD20BA74BDE92AA9BDBD84E93DB5AF0B0B48EBEF3D5C1A593D5FBAEF3DEA58A1BD971102BDFF5DA2BDFFEFFCBDAF29B8BDC0D7A7BD75C5E0BD8C12A33AC0A282BD318297BDE057AA3D9EA6A13DA2DD223D3C65C33DD196ADBD347EAC3DF8752F3D1A8542BD84AD31BCDB59293D99E01A3DC7D3B03D08D475BC2213B8BD03E5AABD5A2805BDD17EAB3DF440F83DCC4993BD4F9082BDC4D16EBD46752EBE88D0CCBDCB922CBDDE95EE3C8EB49CBDF8F71A3EC05A103E12C6ABBC7E00363E7183923DCB5AD33DC0FE683D6991BA3DA716CEBD0E341E3E7122FE3BF48220BE1BA16E3D4DA460BE6F49603D98BAF73D864ED7BD3B11643D77CD4F3CA6D3FDBD308D5BBA5B8FC23D0E9CC0BC80C09F3B479B8ABDE0AD7BBD72C0FABCC5764D3B981D353D94D01C3E2027BBBDF0750EBDCAFFA1BD24ABC33D9E3C9F3D57F16DBDA9BC653D0BA2043EA9951EBE16C5F33CFAF22F3DFDE7A43D4844A03DC646B73CDB890B3D06437DBDED95133EFD5C773D702C4ABC98DE0F3D86CA42BD0872F43AA195A13D80B70C3E61D089BDC7447BBDB411028BB065A33C14320B3DF4AAFDBD5AEC543DBEBB15BD1022CFBDDDF5BC3D2467FA3D63AE633EF846743C184881BB00E51DBE9C90443E61682EBE2D7632BDD09D263E4A07BD3CD8A26D3DEDFF233D928A033DC55E4ABDC955233DABEBFA3DCC8398BDCAE2283D1997C9BC4BB0C33D307349BBCD7D0C3DD0EEC23DF251883CFBC75EBEAB8CE7BDC52EF83D5882E0BC2024A1BDE6DB053E2F1AECBC8A6884BD40BED23D09B23EBD2B303ABDB8017E3D1B8A783CEC0C3BBDC9D0C4BD8C0B53BDF842F5BDA6B118BE44671ABE36177E3E03BF1D3E9A904FBDDFCD34BDD587DC3D5624363DEABFA43C34079A3C984A5DBEE9C80CBEE675A73C293C083E35823B3DC87E6BBDD65ADA3D5622E73CA0DA78BD8A34663D42906E3DB2C6ABBDBD19233D40C449BE6A9C17BE387BB03C8E5AE8BDF2CAF63CA3B9FFBD1C74B93DF931D13C4505F53CD56AA7BD30A80EBE1CBAE3BDA70B863D47336C3C308C1ABB568BE33BE0E7B23CC55A5D3E40E1B43DA5FE563D03D49F3D378C2A3E67C40C3EB7EBA33D1E1FDAB347C7F43D3B839CBE1BA6ADBD6860043D4FE4313EC6D46FBD4C98DEBC380E1BBE00D8F43C44E9043EFCB1C7BDE9B8853D113D59BEAE384A3D97BB78BDF15B9F3D41BECB3CABEAFF3D8E5B7C3DC47214BE3840E53D8007803CD9A6D0BC5ED5F3BDEEABDDBDFCC5683DC5389ABD78972DBCB55E12BE320B54BDFF708FBCD6EF8CBDD5012ABEAC2651BE2A9B7F3DCE8A4E3D6DF22DBC1BB102BC8E286BBDF0C28CBCE22E003E306908BD9C763E3DCCE6123D96B1CA3D06B33A3D367DAC3D00CD8EBD3A32BA3DAC6630BD15206BBDD91B3FBDB400043E4412203DB9F0B0BCAF3CF23C4E75313C768AB5BDFD9E543E861CAA3DDA5DB73DEFA0EC3D7E00DCBD26E6A2BD,'2026-12-03 06:58:57'),
(12,'Tên: Socola Sữa Hạt Điều Thuần Chay. Danh mục: Socola. Thương hiệu: PureChoc Artisans. Giá từ: 119000.00 VND. Nhãn dinh dưỡng: Gluten-Free, Vegan. Dị ứng: TREE_NUT. Thành phần: Cacao 55%, sữa hạt điều rang, đường hoa dừa. Mô tả: Socola Sữa Hạt Điều Thuần Chay được chế biến thủ công từ nguyên liệu tuyển chọn, phù hợp xu hướng ăn uống lành mạnh tại The Sweet Lab.. Calories: 545,0 kcal, Sugar: 19,0g, Protein: 8,6g, Carb: 39,0g, Fiber: 5,5g, Fat: 38,0g','b59b05ab552ef47ab1587305b6fec5de272a4b1eb1521b776ceb66627849740d',0xE118ACBD4F85FB3B455CCCBD5A82683C379F343CB261FF3B1189C53DAA33073E02CBC83C8019A8BC825F713E1B9916BEFBB556BEEAA09ABD0D37953CF62CADBD7D6F5A3B34CC003E1942F5BD0AC058BE8BC799BCC7BB87BCD82F86BDAA215D3D5A33AF3C2E40E6BD5E59B1BB45081F3D878A58BC987A8DBDF8771BBDA4FA253EEDA7CF3DF26E813C997D933DBD6A87BD006C353896766ABE8E91E03DC5408ABC381884BD75F7F8BC0A7618BED4AC19BE3022913C6F0C03BD3E7977BDC68E0D3C821B81BC43700ABC3F74D2BDC09F953D0017D7BCAC12AC3C6176A4BD554945BD07A81ABD390CFDBB20BD8C3C77D9093E186C283C31CC4BBC32432CBE7CAE3BBDB6177B3C8E4623BDB67C2DBDD8AD84BA4B6CD5BD34F524BD652EDA3D95688EBD226A77BC5391C03C8204CEBCCC12B23DD33E35BD7C59B53C3D4C563D5F50CBBD7C546C3D821FBE3DA5B90C3E9ED085BCC092FFB8D05C5E3D1A7CAFBD50D9ED3D67DF5FBB860FB6BDB27EAE3B8572013E28EB473C9FC8F53CB9FF18BD8FEE94BC421B55BDF4BE6ABDAEFADCBDE8AA713D49F2ABBC0024183DDEBBB93D7DF336BDFB9C22BEF81EED3D6840883A8C13DBBB2D56B53D0A35043ED5EFF8BD04B42E3C467B11BE6A10AFBD3C7777BD343D8B3D2D2C163DB93082BC67AF0BBDDF5332BDA4C8ED3B0AD388BB7EB196BCE0539CBDBC4728BD4BF906BEAAE4F93D52E7140BA934613D86C0A43DBE45CE3DE1D8B7BD6372AF3CB20F50BDF6C00FBEBD1D89BD5FD6D6BC189A793B81E7CEBD8F6C7DBCF27DD1BDF20E9C3C732A1E3DAC998ABC0BE8133D8E55E2BDECC1F73D5981333D291DE9BDC7B986BD8021DB39250E763DC900723D2C8A8BBDE098A6BD00F067BD8B116CBD2AFA3E3D3E5A1B3E67E682BC2030ACBD32928FBD468E0CBE2763BCBD0A934B3B8E7DE93C6603BBBD88E12C3E3E5A4A3E94495C3D8794393EC254543DA1E6B03BC49A643BF984C33D6DCD84BC9DCF263EFC67AC3D21B64DBE8F5DCABB1CD060BE2C0A7F3CA62C123E5646D3BDE264973DB631823D3CF5EA3BB6A7D1BCA967073E445605BD01AC5ABD83CD99BD188569BD6BCE0E3D3D30E2BD7D08113D20FEC33DFB2CB0BD3763AFBD4F0AABBD9E68653CE4D5673CDE9B86BDDE8B01BC3675A03DA079A93C288DA73B941E8A3DAE9C263DCAE7ED3CC3AC3DBDC60A10BB887E8ABC322EE43DAEB04CBD780BE7BA604F373D291E0BBC0B8D903C3988943D9F585B3DE8EC223C025CA3BDBE11098BA41E1C3D6DA5013C26982CBDBA8ED13D7C61883C60313DBD40B62EBA78B927BC40B9F93DC46229BB84EBD13CA8D24FBD86801A3E34599FBDF0F220BDA2435E3EFAD9CCBC4200AB3D6BCFFABCCE7ADEBBE8F522BD22EC043E8B6B063E4D370ABDF03E89B81392AABC1D7E023E3951933C6034C43CA892113D99177B3D536E5EBE54FA8ABD3ECF793D569AD43CE29546BEFC96063EFFC49BBBD2B4093C328AEA3D08C191BD2FF6C0BC484191BBC4C4B53D1C0313BD2522E3BDEEFA033CA51DF5BDFA6F4CBDAAFEFFBC86618D3E1FBAA13DD7DB77BD7A750DBCDF1BD93D2CEF873DF06BE53C64B4C43CCD2760BE9A7810BED5AB813D7A9DE53DF2D2E6BCC5BB88BD4BA5373E2BC62C3DD5780EBE00B7713B9D2A913DDD695EBDA1D0333D0C3312BEC594C5BCF51839BD9000B7BD7912F33C12D35BBDB73ED93DD4F8BD3D025D0F3DEFD420BE07A9D7BD02849DBDF5201B3DC5FE8CBC015BE5BCA35083BC6D55063D4BC8403E46BADE3D4781D33B5BD98A3D0F08383E6538113E7C51163EBEC4DAB35B8DE93D456F87BEEF06CDBDE621893D4435133E759D2ABDA55067BC167C06BE710CF13C1B05443ED2FD16BE4AD2043E0CA84FBE169A923D7FA00DBD7AA78A3B288B3B3C0B062E3EB5FC8E3C07C5E7BD305E533DB42111BDB35037BDE67DD5BD209E88BC636AA5BD80EC87BD894246BD9606FABDEAA682BBF478CB3C85180CBD93B8AFBDBAD355BEAD633D3D2831873CAC9C193B5E3347BCED8A81BDA94782BD7292A93DF62717BD619BDB3C06030C3D0C56A13BD4EE103CAD3D0C3E3BF84EBC8DF9613D58792B3AAFD7BFBDE46F1BBD944EB03DDFD1363CAC417FBDB2BDA13D031B3D3D3880C53A85F4083E40A5F2B9F6D1523DD560E53B8ACBC2BDA222A0BD,'2026-12-03 06:58:57'),
(13,'Tên: Thanh Socola Protein Bơ Đậu Phộng. Danh mục: Socola. Thương hiệu: AuraBake Clean Treats. Giá từ: 52000.00 VND. Nhãn dinh dưỡng: Gluten-Free, Sugar-Free, High-Protein, Vegan. Dị ứng: PEANUT. Thành phần: Socola đen 70%, bơ đậu phộng nguyên chất, đạm đậu Hà Lan. Mô tả: Thanh Socola Protein Bơ Đậu Phộng được chế biến thủ công từ nguyên liệu tuyển chọn, phù hợp xu hướng ăn uống lành mạnh tại The Sweet Lab.. Calories: 460,0 kcal, Sugar: 3,5g, Protein: 22,0g, Carb: 24,0g, Fiber: 8,0g, Fat: 28,0g','e8cf43f6b2f04ba7dc90e1344144ffbf59db327d5390889addfc53f80bec1929',0x386005BE3CD47EBD20B389BD568C7FBCF96759BBBAC54ABC5D521C3E603C113EF9D15B3DE91303BDACFC463E8CF2DBBDEDFE2ABE4C1C43BD49CCEF3D1EB555BD2BC3533DD866133D9E7DB4BD65695FBE8810713B72850FBD7B982B3D9E62843DF3EFBEBC3AFE18BE61704F3DE8C9653C93B22F3DFFCBA7BD10D287BDC0A21C3EBF8AE63D5675B5BD6D5AC93DAC2F2C3CA3C6F6BC7A8190BE19AC513D5DD098BD702EE53C23F8903C0762B4BDB5342ABEB1120C3DA581B73C08F5E2BDB7537A3D06581B3CFC9E23BDCCDC23BE40B0A93A7BDD87BD2F36B83DC9AE233C40F288BD273AE1BDB28F2D3C03C7D2BD52F8EC3D163C85BD6C63E9B9469E99BD6660D6BD6C44493D8DFC9EBDD4ACCFBC11271EBC164E93BD2A5B6FBD868C833D955C05BD800135BCC74B0F3D741C833C288BA83DE63349BDD4BF773D1158083E1DE8D3BD1A56E03C4CFF853B32B2583E5FC5873DAF85353CE5CD843DCE58DBBD7EB99B3DA3733E3BB45F54BDC7A8573D6E1C483D30DB393D2DBB253D982309BDBE0B5FBDBB5689BDDE979EBD022BE7BD33B9E03D3C9926BDFBD1403D7404173E7D8094BD65C1E5BDB9C20A3E15B5C5BC2622393DE4051F3E4D2EF73D0218C8BD8D9BF1BC5478F13B7AB50CBECD5CE8BD804A903DBA0B1D3C488F05BD8078A3BC235F0DBE07E9093DA69507BDFEDBB03C1676BC3B322E93BD636F973CDBF8BD3C2774070B01989B3DB896923CA14BCF3DA269D2BDFAC7D0BD4CA0FEBABC8311BE97EB2EBD6C3ED4BBD41E48BDECB519BE85C562BD2E809ABD802F3B3D6E05313D7668DCBDB6BC073C8A5665BDF6F1DE3DC430B23D4C28EDBDD051EFBC1414F93A1E28C13DE787523E98DD90BDC41009BEA69303BE81F311BEE02E1B3D6666B43DD1759ABDF4D6C9BDBC64A2BD2A682BBEE7D118BE048AD1BBFA21C83B40A00DBE66713E3DF4868B3EC8B459BDAB99713B0C5F243D94880D3C3EE006BD1C7B8A3D020E95BD9EFCB93DCCFF143D7896BEBD4ACBF6BC1D5E2CBEA0DA983C499339BC5269EFBD7DEBA53D7CA1E33C9FDE423D7F67AE3D6B2C8F3DA17428BDC2ED2C3C7EA392BDF9ABA0BD21C112BD64EB10BE7F970F3DE966FE3C201FEBBB4C76EBBC3711D8BDAB88923DECF4B8BD71AC8EBD58FBA7BD8F0D1D3D98DCB73C8A9FBC3C32C0883D548EEF3DC13DA9BCB0B04FBD7CBD623D14760CBE0474123ECA1D733D6E5892BDC0C5013E6457A83C71C7AE3C42D5893CC1DAC03DFA99693D45F930BE6A3FF28A40F1403DCCFB9ABBADAE6EBD1C6BE73D87308A3B79315CBDF7912B3E7551AF3CB8593F3E88E893BD7216473DF9E78DBD781D9E3DB83BDBBD5EC64F3C39D1A63E8A8D78BD6A093A3E012E4ABDA5E30A3D9E5EC2BD3CE89B3D4D94323EC651183D79F4B3BC5D02EC3DCA290E3EA59F1F3D80C8B83DCC3DB63DE319E33C59864BBEFBA2A4BD1A2D253CA93EA43C9A232BBE9966193ED4AB52BD0B418FBCDF6F893CC01D2CBDC47AD73C055D98BD2CAF953D4656E7BBA283A8BDFC87CE3C6A2800BE792C95BDEEEB15BD4854553EF8C5C93CB4D40C3CEEE6A7BC32C897BDCE16F63C3E3F07BCD868E73C606678BEFA7FD5BD040E5EBB4740833D16E0573CCD23453DF5092D3E55282B3DA8C58EBD18C472BCD8E3D93DBB6C8BBD539D2EBCD8A73DBDD23DB73D1E95363D61677A3D829A8D3D79B1A3BD1DFD243DB35EAC3DC1E6543C2CDB57BE01D981BD18FDBBBD9148AA3D5121FDBD3035C83CF7E92BBD9D36B63D14A2373E6F6DE93D44F683BC6668193D261A003E2A85403EDF225E3E655CDAB311AC423EBA15B1BEF2C6A7BD1FFDBC3D730E153EE8CE59BD5E8393BCBAEFF2BDCEB8433DA74F2F3E136112BE2E86573E24DE5FBE7C4AC63C74446EBD120CBF3C7AF238BD02241B3E41CB07BD8CEE15BE3427EA3BDCCD553CD5281EBDFE3CE6BD43C68D3CF049FDBD67B5DEBD941F933CFEB0ADBD24E28ABC74A7DF3C945078BC984160BD743D06BE2165243ECAA3C23B8731B83CF13F423D44B3AABD64C36A3D5A71D03C0BACC1BD8AE06E3CC4B80CBCAAA21D3CF19626BD51C9B43DEAA10C3DDB74953D40593CBA834DDCBC073A0B3DB6D1E13B9325F5BB45C585BDC3F66D3DEDD614BD6732A1BC8E5E3B3E8E879ABDDEC1F33C9F24023D44F52EBC38E9B6BD,'2026-12-03 06:58:57'),
(14,'Tên: Socola Đen Gừng Mật Hoa Dừa. Danh mục: Socola. Thương hiệu: Cacaovita. Giá từ: 70000.00 VND. Nhãn dinh dưỡng: Gluten-Free, Vegan. Dị ứng: Không. Thành phần: Cacao Bến Tre 75%, gừng non sấy dẻo, mật hoa dừa. Mô tả: Socola Đen Gừng Mật Hoa Dừa được chế biến thủ công từ nguyên liệu tuyển chọn, phù hợp xu hướng ăn uống lành mạnh tại The Sweet Lab.. Calories: 530,0 kcal, Sugar: 18,0g, Protein: 8,4g, Carb: 39,0g, Fiber: 10,0g, Fat: 36,0g','dfe2fd8be9fa135761da1f0bec6b9efdad1b55dff6f3f1fc82d15ff83f49a103',0xA669C4BD78E4693D486FE7BDFF07AEBB0A79BABA86A01EBCC0E5153EEA9D2A3E822FC63C7ADBBEBD1269443E4E6830BE14886EBE4008D5BD712DB83D7ECAC0BD52F194BD0FDE013EFE839ABDFE3233BE8199C2BDEA1ACCBC67B25ABD1F8F963DEB5A98BCF623DFBDAA47B73DF61ED23D99DAC33C643E6BBDD405FF3C8B1D5A3EEABB513D889A70BC489A473D0BF42ABD229E243DD2708EBE58BC603DC8A3CBBC413C6DBC90D02E3D50EB01BE588DEDBDB060AF3D408E523CF598D8BC6EF20BBC5B79C43CE89841BC78E704BEE2C7013E14CB20BD7427783DE62CECBC6C69EEBD2A35F33C5A2FB43CC6F3F03CF3AFB53D7AACBFBC462DF1BB722A15BEC50032BD013F173D4BD5A0BD3327513C7133D7BC2DDA0EBE9E151CBC3845833D3D6BB0BD0E01CCBBB79C6D3D0AD6CFBD19A0103EF31297BD97DA913C2FE4DB3D1EA3DABD24AF943D94665C3DEF05313E94CC8E3C773DB4BC46968C3D9CCE93BDFED5943D18E9103D70A100BE46B5DE3C74084E3E2411403C9FF67B3D0B2C49BD5311DABD99FE4ABDCA1B86BD6AD8F2BDFE95BD3D90EEA03C9959013E22B76A3D2084F239E4A0CABDE43F023E852160BCAF07BE3D5A99C63D3AB90C3EBFF400BE065C253DEE1A9DBDFD6C02BEB3DBA2BC1418933D229468BCBB8B70BD8AC4AFBCFEEF8DBDA498B73C41449DBD0C311CBD4400E2BDA7E007BD601A13BEA16E253E1694150B4A5D45BB4220F33CFB880D3EC22E0BBEA67ACBBCB844E2BDAA972CBED8600EBEAE74F53C88FEDC3AD709D6BDAC4C31BDD0B526BEC78DB03DCD80043D9F6648BDB7337A3D62F8E8BD06CFED3D8703AE3D201DA8BD87A7AFBCCC3E34BA734E863DD9B10F3ED375F33CF2E59FBD44E6E0BD74B5F4BD86B1043DEA85333E625852BCAFACCEBD03CE2BBD9C1C79BE30F5EFBD2B329B3C5EED263DA4FC00BEF15F143EA2CEA03EABB89A3C7A45523E0B75AE3C9BAC0F3DE40FD43C4838283D82D3F0BD2B6A193E61A1AE3D26CE37BE2C2023BDC65884BE7254163D7017113E2F01E2BDDA5032BCDCD01ABC3FD8C43B0CEA90BDBF4F073E735D86BDF273B43CEEE257BD8C4882BD9649983BA42860BD6F65A13CC61DC63DCE403DBD8D8D9BBDB8C5B3BD558EA73DC08E17BCC71E70BD420F26BDFA39A83D6A6D243D637C12BDD8F13D3C42CA0F3DB0ADCA3C07EF85BD7D64EBBC78D3B7BBB80D033E1F1CCF3B0EF0B23A23DC83BC990C403DA6F6753CA8E5083E947C833DA85F153D3B0810BE483C058B27021C3D686D563D587675BDA669E63D73FD1FBD9D186EBDB3EE8C3B0885D23C3276003E7EF5D43B708E88BBE97E47BD890B2B3E708238BDC98218BD6E9B3A3E546A0BBC03368F3DEA55F1BC1C82B6BC522C86BD795F823DCB5E283E11DF04BD1524313DB051613CAD1CF43D50BB56BDE4274F3DA6393CBD9F21653D7EC93EBE6672F2BC21B5C23D7EAB3D3D1B9847BE341D623E0E6A4F3D995546BD6A7F9A3DD153B0BD672D993C9CCFE1BC84F6443D34C69DBD4AB286BDD1D7F03D31C002BEB1CC5EBD325F1D3B39499E3E860DE03DDA3BB2BD4D8F67BDEA03A33DB1A1B23D5318803DDE8B56BD629087BEA59950BDBE56E93D66491E3EF2AE6CBC5E8CFFBD0D593F3EF396C73D431E1FBEBCBE143D60FB2A3EBE15ADBC363E6D3DE84EBCBDDA60253DBA8A07BC279B48BD3454633D1E2B09BDF3B9A13D8E02FA3DB0C569BA09873BBEEF61EDBDB770BCBDBC28D73DAB9C04BEAAD3E2BC182322BD909C373BE254473E1E7C4A3D1E89433D97A2343D0BA7563EDD71F73DD924C73DFAD3D9B3C885D63D7687A1BEB05700BEA4DC1B3CF5C42C3E7D9A1CBD5D5C82BD5A1A15BEED0E4B3D1C39093E7E81C8BD4A27C83D582772BE0632543DCF0FF3BD40F3873C1EA788BD6051153E177265BC0D9419BE2EA00F3DDE55A5BC7704B0BD95A568BD301FCD3C339AC2BCA238ECBD104A6D3A2DF7D9BD6061463D848B2CBDCD0F85BD967F05BE2EB230BE8012D43DB44D0DBCB672093D8501B23CBFD6CBBCB69644BD0FC9E43D24F5E8BDA5408B3D1900C6BCFE5F36BDC4F8573DEA0D2B3E74F219BD7D9D903D02ADFFBC3CC8A0BD24B40ABD3A3BDE3D5F4F5CBD8E63ECBDD22B163E0ED314BBE77C82BC9454473E9CD1C0BCBA54E73BCC3C493C237EFEBD2BA285BD,'2026-12-03 06:58:57'),
(15,'Tên: Viên Socola Truffle Hạt Óc Chó. Danh mục: Socola. Thương hiệu: The Sweet Lab Signature. Giá từ: 121000.00 VND. Nhãn dinh dưỡng: Gluten-Free, Vegan, High-Fiber. Dị ứng: TREE_NUT. Thành phần: Ganache socola đen 72%, hạt óc chó Chandler, bột cacao. Mô tả: Viên Socola Truffle Hạt Óc Chó được chế biến thủ công từ nguyên liệu tuyển chọn, phù hợp xu hướng ăn uống lành mạnh tại The Sweet Lab.. Calories: 560,0 kcal, Sugar: 14,0g, Protein: 9,2g, Carb: 29,0g, Fiber: 8,5g, Fat: 44,0g','559d8eab90fd016d9d335247dce8d614a3e55e8a15d6be5823f46c789ee6e60a',0xA6BDBEBDD2F480BD5F8A62BDB6CF453DDA5EDC3CB55D9FBC6C82C33D670B273E8D3E123DB7E38FBD61EB843E5DDAF1BD4E6D6DBE762FC1BDBFD7E9BB8CD2D6BD77DBAF3CD270CD3C042C26BD162D13BE81F494BCA3572EBD40531FB9591BAF3DF3124D3C317CE0BD903CCF3C6422443DAE3C2FBD7B7771BD296D13BD745E2C3E6607473E07A2CFBC1BD23E3D4A2877BD2868373C01DB54BEAC942B3E3279ADBA981D32BD7158A4BDCC11C9BD6DCBD6BD47541F3DE2B14EBDF2AFB3BC63DDFA3C4E2660BD9D38C33DEC2A0EBE8A62BABB55EA6ABD000F3C3AE77F9ABDACB8FE3CA88AE8BC7BEAB2BC8725AD3C9D2C233ED2A1283DF43F563C9DA317BEAE3241BD20431D3DC0B050BD2C542CBDB4DA64BDD27884BDE01BC4394EF2A33DF7EE88BDD4D646BBBDE3223D99150BBD054E0B3E043499BD156FA0BCECCAE23DC34F72BDC87053BC8697D93C3D23F73DF5889A3DE6ABC9BCEE77813DC1327DBD9B36DA3D09990E3DEB6DB1BDECDFBFBC8A4E323D20F065BC6D81A93D2625FABD7CEDDEBCB740923C355FD0BCFB0BA2BDADD69B3D4B4813BDC0292B3AD740D73DB7379DBD026B3FBE7C74F73D64EC19BD62A5D6BC0E7A433E4C288A3D1D501EBEFA93813B500ECBBDF6D2BABD1F8ADABD67CA8B3D8407A83CFD1404BD0BD2FFBB54463C3DBAC449BC266616BD2C7D483BB7F8A0BD16B7FEBDA24710BE47930D3E6C7B050B5C1A033D6C00AE3DF2CFED3DE1FD59BD6D44573DF8143DBDF2CD29BE9135FDBD837871BD8B354EBDAD2391BD5DC8773C467CD6BD35BF713D5205BC3C18C980BA523E853C5842EDBD6E47FA3D1C73743DF33506BED9514CBDD74023BDFD50B03D70EF783D2A1DD9BCFE98E0BDED9AB3BBE80E0FBDEA4E8F3D4D82543EB26ABABCC55D87BCED3B8FBD8F00C3BD427BBABD7CAF86BC66D67E3B413B13BE8B8E273ECF27413EB4EDC83C42D4FE3D87D3143DB91470BC2F2C6EBD2CBC063DDDAEF43CB583213E356C873D70134DBEC41CA63B114505BEB7F08C3D9B6A193E6CD6ACBD0C53D9BBB7E7A93D56C98B3C79CD393C30A31D3EB21D0FBD5292BC3BBA1F86BDE7D6FDBD4A2F8C3C7A45D0BD4C26C6BCACDB693DBA78BCBC0990C4BDA80AC0BC8DD220BC52B15EBC908903BD2C6620BDECA0843D2824863D0B06213C30608ABDF406913CF563043DC0A7EA3AD80C20BD57831DBD4CC6BD3D552389BD48B09B3BFA6A49BC1682A93CCF9B11BDCB098F3D2A9AE8BC8C8B313D4A37B0BD5FBAED8A534F903D6009E83BC7BDB4BDEECCDF3DF7C578BCDFA3FB3C62403C3BEA9799BD5CEFD73D0402B23CA095493D940880BDB7A5D43DE295E8BD40026BBCCFDA493E7092AE39040FC33D688A5ABD5A148EBDD12A79BD5FB9C33D916FAF3D710C53BDFE0834BD2DC5C13C85F8A73DE889F03A9C7EDE3C4297DF3D3231313BB31F43BEC3F018BC2659D63DFC432C3D079CCDBD7B31243E54B523BD2AC4983CD39FE73D79EC69BDDC4620BCE8EB65BC305E5E3CE1DC41BDD58B96BDC48E983C99B417BE111894BD05DB0A3D9C79AD3E9FC6A73D4A1891BD51E65FBD6F10A73DD87A003EDA96A9BB739A133D8D7965BE01561DBE9556BA3CD5A9F33D700172BCBCE130BD8D293E3E7C96053DEC431CBE2350A13DF6739C3D7C1F7CBD849F1C3C020ABDBDC064893BD9535C3DC0CEC2BBC65A29BD54B174BD7DCDBB3D5ECF9E3D1576E63C84C601BE3245D7BD0E5289BC24AC933D1A8150BCA385B5BCA0BB92BD469CAB3D6376443E281B1E3E89F4213D89A4BD3DFCF30B3EE5CCBF3D3B82303EC1F7D9B38286D73D0E666CBEEB9DEABD0302783D3547083E98A953BC24642CBC7979E7BDCABCF63CCA42543E4415C5BD48FC333E877347BEF2C8EE3DAA069FBDC1E411BC44F1C4BB64452E3E2E1934BBDE77C7BDC7A022BD89FE0F3D3D9267BC437AC7BD95310C3B09E40ABEC485CABDF0C8FB3C463D2ABE348FD83CA6D4753CD04B05BD8CFAD2BDA0E569BE3016F63ACADD443DB91061BDC08B60BD0EBAA3BD88CC9E3D7C5B843D6E35B3BC88733CBC5C24CFBCDA6B7C3DCE8A68BC44179E3DF522B1BC9493C23C7825233DD92406BE1ABF9ABC496E9D3D00451F3C31B0FBBDBE5A4F3DF0B0253DA6BAD6BC1D328F3D02ACF5BC6EF3383D56857C3D022FACBCABAB05BE,'2026-12-03 06:58:57'),
(16,'Tên: Bánh Ngói Hạnh Nhân Tuiles Siêu Mỏng. Danh mục: Bánh Quy & Bánh Nướng. Thương hiệu: NutriBloom. Giá từ: 135000.00 VND. Nhãn dinh dưỡng: Gluten-Free, High-Protein, Keto. Dị ứng: MILK, TREE_NUT, EGG. Thành phần: Hạnh nhân lát 65%, lòng trắng trứng, bơ lạt, đường ăn kiêng. Mô tả: Bánh Ngói Hạnh Nhân Tuiles Siêu Mỏng được chế biến thủ công từ nguyên liệu tuyển chọn, phù hợp xu hướng ăn uống lành mạnh tại The Sweet Lab.. Calories: 495,0 kcal, Sugar: 4,5g, Protein: 16,5g, Carb: 22,0g, Fiber: 7,5g, Fat: 37,0g','ef8bbb7bbabc59a4302a17b9b5c5b43b600026b6b86c0b7bbb92976b7c93b76a',0xF50AFFBDCA42603DD450963DB241BBBBF43EE03AA44DE03B14AF0B3E9C71F73DDC6708BC727B34BC19BA813EFD1E17BE511337BEB5829BBD98196A3D21D705BE0081CBB81C32363D518F2BBEFAE992BEA637203EC5A46C3DB4EC2F3C1050743BCED38E3D9B4925BE76C1F53C1C6D17BD6908323C742DDEBDE7EC3FBD11DB093E73D80B3D928A7EBD97773D3C52A1463D32FF073D29DC6FBEC095933DF69B42BD1A04853CF3C7DBBD6446573D2539ACBE092A303D7014AF3C5A3414BEEB65513D1B9E8A3D1CCDF63C92AE35BE1C641A3D56C5983C2E8A023E47CAF33DC398C9BD0581B8BD0456B43CE4FCFB3A32C418BCC08A2ABD1E55853D676E07BE1A7A8CBD52B39F3DADBF01BE093480BB9C4178BDD1251CBDAB55A93D880914BDCD03E8BD57531BBD1E78463D17B4D1BDC94D283D06874CBD6AAE9DBBB382883D8F7716BE5F9C093CA8FA9F3D806F533E68BC68BD481EC2BD107D843D124EE7BDD4EC1D3E60FAFAB9CA0A30BEEA908C3C5833A9BCAF09AE3B6967E73DAA1485BD7241DBBDF2C9C3BDFF999FBD905BF4BD929C723D6FE4113C1B169B3D6F21CE3D00B693BDF0BB4ABEEA8869BCDA1AC6BC6144C2BD152A073E77D0B53D1C40EEBD5BBEA53DA313F3BC521F9DBDEE5B2F3C82884C3DE999993D069B30BEECF38CBD049D123D7C8432BDF58342BDC53E963D6D6D51BCB2F25EBDB3485ABD3BFB2F3E7366D60A2FB1BB3C31DCD1BC39B0AC3D84B502BE43EAC13D2AF971BDB9EA30BE796C4BBD3868F8BB9D2D9EBD3640C4BD3AC8B5BD58D88CBDF24C723D0EE4BA3D827004BE7C8DA33D992119BD7CE1EA3D891C833DB98130BEF4B8F63CE27BCDBC9421C63D78199A3D94C9AABDD2B333BD8330D0BDA22A8EBDC3D2193D28D0263EDCD1B2BB8F33FCBC0108ECBD5C803ABE3CAB203C8B3BE8BD334A11BDBC8566BD9EEFFC3CC6E11D3EAE89B0BDC8AD833D5D7BA23D18A092BD0AC7A03DC55113BDB18B87BD8213163EA57F243DC8EFD6BD9693C13C336F5ABEBA39D1BB1164AA3D6C860DBEBB6E503DA878F9B915E2553D4513073D6F1E043DBFEF24BDA0C363BD4A3A4F3D45F201BEBD9B38BDF0DDF5BD4DC11FBD864D9C3C61E7A13D8A38AFBD3C5607BE085FE0BCA97C5A3DB53F25BC76AA4ABD48EABC3DA210B83D72AE79BC416C173E59F4A83D92A11B3D150137BC1E2D22BCEE83ACBD904FD73C5096C9BD02C780BC7648383E697C2ABC71527EBCFFE0AE3DF1B8A23CDA150D3D1CDF20BEC871C88AD6499D3DA970CC3D3602DBBD86510F3E062FB33D8C0320BB4F50063D6C8E463DB62C043EB84DABBD1F4C103E728AB6BD1D985B3DA40788BB732D093DC6C1E13DEECD573D9A08473E53EF92BBF44CE43C9C0DFEBC0CB4523DCCE04FBD0AEA643D0ABAE23B74C7EB3D4D66563D0A0ED73CA641C3BD5469573D32BFA93D0B7A37BED0DE15BED2E31B3D60BB1F3D36DDFDBD10933C3EAFCD6B3C08F0C4BD8EDC643D59453FBC2A14C63D34AE233C6674C03CD62594BD20A22DBD8C15B43DA3390BBE880515BE1C52E0BC7761633ECAC99F3DD02E1F3E4D5174BD250F18BD6CE1C63D8CF6AF3C223257BDDA288BBD8F5410BE7402A5BDBE4B653DEF12D03C877946BD0A7B793D0F2D1ABDE2CCBC3B2F3EA0BDE451FD3DB51FF3BDD62721BCA2BECCBDB366423E1366833DCAE19CBD204913BDCECD86BD4EACD23D6468513DB26E87BDA58BD5BC731427BDF62731BDCEAC8F3D5E7BB3BC3131203D3AD010BC10AA053C23702C3E65C0753D922125BD0EA4BE3D9AEA3EBC75220E3E939F503E08F1D8B3809E393E684FBBBE063F0CBEF7EF243D3D45E23DECB5B83A962E253CC553E0BCEBEF0DBD8FC2133E39EFF7BCCDDA813E47BC8CBE14A2C63CE0B184BD306D11BDD6E0103D1A5B743E4E81713D9E00A3BC1C11373D3E3DCA3CF840883C42BD10BD5DAA53BC8248FB3D2E3C81BB1CB1893D088C40BD00F50ABD9A2AA93D0BD1AB3D1860A5BDBCA43BBC341D2BBCE857AD3CAC4028BDF9FB943DED46FABD6624573DE3F21B3DFA61B6BC8E58143EDA55083C2C883E3BAA88AEBDCAFEE63B3AD9AFBC4CDC913D4630B0BDF1C8F7BD87BEEB3BC450023E263C003B88740ABDA026C5BCBA01443DBE25F8BDF26B093D21A7F1BC1007473E5B942E3D125B8ABCE585AE3C,'2026-12-03 06:58:58'),
(17,'Tên: Biscotti Nguyên Cám Hạt Tổng Hợp. Danh mục: Bánh Quy & Bánh Nướng. Thương hiệu: NutriBloom. Giá từ: 115000.00 VND. Nhãn dinh dưỡng: High-Fiber. Dị ứng: TREE_NUT, GLUTEN, EGG. Thành phần: Bột mì nguyên cám, hạnh nhân, óc chó, hạt bí, nam việt quất. Mô tả: Biscotti Nguyên Cám Hạt Tổng Hợp được chế biến thủ công từ nguyên liệu tuyển chọn, phù hợp xu hướng ăn uống lành mạnh tại The Sweet Lab.. Calories: 415,0 kcal, Sugar: 9,0g, Protein: 13,0g, Carb: 48,0g, Fiber: 8,5g, Fat: 18,0g','75d89a692c0cd43fcc792505f767ac3f2f4b2829e162da83ca11bb7973e16a24',0xBD42EFBD5FDB743DF3CAD4BB0A5DB2BCB513F33CDB769D3DF8BB2F3E30630B3EA5EB983D4A44553C04B09E3EB8F042BECC67DBBD180E52BD304300BDD67A4FBD66A676BCCC4DAA3D974814BE808C86BEB5056ABDB46F883C6915AC3D56DF603D56620EBC339745BEC0F221BDF006843DE32C113CDF2D76BD109F013CD7846A3EB3250E3EE09ED43C55261A3DB2028CBDD8748EBB7E754BBE5C682A3E9E6A513D7CE3C1BB27FC9A3CAE8BC73C31D38EBEF8D70A3D034FFD3C9657C7BCEC6822BC00AC3EBC9EF3423DA40923BE0FFF0F3ED6C886BDEE28983DE534973BD8775FBB6C4418BDBE2A91BB31C317BDD44ACE3C1495673B9E85E73C12CFBFBD92EB9DBD8432DFBCA62DFABB402C4BBD8A0A2EBD471ECB3D8C71C13C44703D3D64C734BD965BDBBC92E1DD3CA8BB83BD90A634B9557C35BC808D7D3A6208113C87A7E6BD50503FBE86544E3D9A201F3EC40434BEA5CB0DBE737F0E3EBCFBBABD21C5243E49CD82BD1D5F2FBE5219E4BCA8A13B3D784FAB3D3407703D82406FBD6CE7E7BDBC5BF3BBB817A8BD3682F0BDE9798F3D7CDD613D5737FA3D4E61113C4AB7DDBDBB7637BE0D68683D1BBC863DD4D596BD5149BD3D607ADF3C214C11BD1EF87FBCE0DB5B3BB2111DBED79D91BD70B69B3D0ED835BDC01CBDBD30A855BD0431E73DDCE40F3A805FA7BD42F6DBBD4E50ADBD73BD2EBE2849D5BDB2CD453E49EE0B0BF9BE753D986EA63D30DE143E57EB173DA054373E1B5E7CBC9CC0E5BD3DF000BE7096ACB975D90FBDAF619FBD35CDA2BD67AD08BE341865BD1C8FABBDDCE50CBC0AEC88BD540EB4BD053E463DE7B4B13CBEB7CFBD7D9CA5BD164BB4BDD921C23C92D4123E40AAEF3CB4AD17BD87A02ABC9DBF153DDE39113DD2B7553EF62AB2BC45C6E5BDF9F3BABD86E91BBE107A43BDF0A2343C4E1EC73CE64AADBB09D1B53D05044E3EC648FDBCE1B1033EE101F73D450830BD3493E9BB1D00013D12896ABC882A383E6A21C23A92EFBDBD070E0A3D66B0F1BDF3F31E3D80EAE13DCB8B82BE6A53C13C907AE5BC8230F9BC4151E53D30D20E3E8ABD81BD8BB5F4BD481DBDBBEC716EBD07116ABBC4C3D4BDF634FC3B1117083E68EB8BBA2AFF87BD6B24FBBDB230C03C90A935BD6C80E2BC20E81B3905548A3D211E83BD4BAC343C171DBB3D24E313BD6EFD523DAA41CEBC80DAFBBA22B213BE6C14E73C72F083BD41B8B7BD4BB0033EBF25AB3DD90BFEBD7C1E5D3D55CE133E1CA0AD3DEDD6F7BDDF93F28A5186813C7F650E3E983618BE3E5E8E3D12677A3D1453BDBC8D9B003E08FB20BCCEB6303E5534BCBD19D3423D5E3586BD64E1E13DC82EFDBCF1EA6C3DCC2B723E099E0F3ECAAA3D3E80E9863C6A8D1F3D564343BD2ECA9E3D6E006B3C287D93BB1C4480BD6FCE1E3E6FC83A3E9DCD91BD0162C23C89B3A23DFD49123E50C094BEE6771DBE11F3033E38291BBC35F12BBE43735C3E719CCFBC7B0DE1BD9BCDA93DE2070DBD51233BBD96BEC53BDAAEF23DF72905BE484A98BD9AE7E6BB7C1505BE5D874BBE184454BB24BB4E3E9C9ADA3C9557D4BB75FA1BBD911A70BC36AA0C3EA60B61BC1515323D2CC3DEBDE224EEBD90BAD3BD21E4123E581616BD7A5BA4BDD63CC03D0EEE643D8E4F9CBD8C8DF3BC43B9783DD02D58BE8AC0BE3B685B0FBE0F8E023EEB81643CF59B02BE37D9693D3E6A19BD6B8A033EAC8FD73DF1AC113D1E7EE1BD5CCFEDBDBCCA58BD10908F3D4E9471BD34851F3B460396BD34BD363C037D7B3E5A501E3D48A465BC6037B9B917A10F3EE4106C3D9FA6323E0BC7D8B38887B23D56698CBE6E8BE5BD79930E3D7D422C3D6CEC52BDED93A43C820E093DAA27FFBCA29E213E84CF4BBDAFACEC3DE22B55BE85ADEB3CDEC0203D2029373C96972BBCEC795D3E367A6C3DB915D0BDE8C1FDBCA2B98A3B8799423DE7FFC8BD3EEA18BEC3B18C3DCADB2EBCB0A3B9BA9DFEF8BD1C8DDD3AFA2FCD3DCA5A4EBB46FF2ABD64BDCCBC055F883D0A8051BC56831FBD2790643D8F67CDBD0BCB593D6F96A03DC80C9EBC746E55BC3E0F473CDCEA493C65CCB5BD7268353DE529623D798F763DC623A13BF69F02BED574E9BBD0370E3E3C4C823CEACB14BE57C9143CE532AB3D10F728BD49EE853DFDA7893D0A18F13D1CCE9A3DE849EFBDF76AD4BD,'2026-12-03 06:58:58'),
(18,'Tên: Biscotti Matcha Hạt Điều Giòn Tan. Danh mục: Bánh Quy & Bánh Nướng. Thương hiệu: NutriBloom. Giá từ: 120000.00 VND. Nhãn dinh dưỡng: High-Fiber. Dị ứng: TREE_NUT, GLUTEN, EGG. Thành phần: Bột mì nguyên cám, bột matcha, hạt điều, mật ong rừng. Mô tả: Biscotti Matcha Hạt Điều Giòn Tan được chế biến thủ công từ nguyên liệu tuyển chọn, phù hợp xu hướng ăn uống lành mạnh tại The Sweet Lab.. Calories: 420,0 kcal, Sugar: 8,5g, Protein: 12,5g, Carb: 47,0g, Fiber: 8,0g, Fat: 19,0g','f7557a2cc2dc5ec8f05d0dbf1a1fb27e0f2b5bc033e3d0a4f5d46e676dda7f97',0x092EAABDD813B83D22D7563C5A94F9BCE8C46DBCC8DABF3D11BF0F3ECA8E073ED290EE3D1C73A33B608D4E3EC04E71BEA26FEABD76E816BD0A2FC03D242A0ABE3A35E03BE783843D3EFD0BBEE2965DBE5AF0B8BCF9BF1CBCDD42923BBA22843C7E297ABD06CD6DBE2DDC9A3C58CD4D3DD24380BDD7CEA7BDA4AF293D05E94E3EAD0E283E6A714EBC093AEA3CB0E308BC954768BD183C8FBE5D5A213E9D312A3D25B8B0BD27E3E3BC288247BD7DE78BBE6613C63D16D217BC71B3203D88F1D23CB9B1223C131493BC7C3B2BBE06D1073ED69187BDEC57433D9249653CA2A8FC3C02A6C3BC300EEE3CE2108DBC6A75163D01DE453DC693AB3C967AFEBDB66FBEBDAC6522BD0C109DBD970E9DBCE6FC03BD9E1FB53D1EAC04BC0B2EA13D54BE36BD7ADD6EBD8CB871BB3A5972BD521F773D3C11F4BCC249C6BC4CA7563DD671D3BD5D6D28BEB4BFB8BC99A0033E9320DABD5F4F81BDCB482A3EBCCD8CBDC695433E1250DDBC151812BE2D3C813C94AFE43D44AA873D4A22C83DA80B37BDBDD6E3BD3590E1BCB4B40ABD8CB084BC8B9FAF3DBBF93B3DCE3A9F3D76A20E3D6046A8BCA83422BE2066D23DE0FF613D928853BD6172BE3D2F287B3CF00177BD65E265BD80CCDA3C7D1FC2BDAA47E7BD604DCC3D7E02D73B805C94BDA57C22BD7DD7F83DB2A4513D9AD45ABD9DAFB8BD1D772CBD6A1BEBBD36612EBD8B28463EAAF8180BDA10F23CA011B93CA4C29C3D4B510CBD395FDA3D9D13FDBCE3CF49BE9DABE6BD57D7A9BDC6BA6ABD4E91A8BD90BD153BCDEEE2BD0A4224BD8F5B27BDFE016FBD1150813C141F85BD6485613D06E4EB3A98DC1FBE0FB0A2BD533A58BD624A22BCF8ED053EE4D46F3D8A3AB5BC9B730FBDCA21C0BD336B033C9C35363EF5708ABDD7FA9DBDC23701BC8303FFBDFD45A7BDBE2BEA3C15346F3CC115CABDE7536B3DC5B6CA3D2E837B3C282CE03D0605BD3D507674BDE037B2B96876983BDBA0703DB7F1723E98B25B3CDF7B31BDD02A7D3D10041EBE0255E83C1C6B043D71B44CBE24DD6B3C82B84CBC97E9573C97BF093EBA7D023EE57CBCBDE1198EBD306DC93C5232C0BDD8D45B3B2BCE04BE3312DEBCFC4FC13D86753F3D7A8C83BDE4D38BBD03B2B33D6E8DF93C1252D7BBF20580BDA2AD813DD6AF883DD29E7BBD00C2E33D6EAA19BC4924153DBAEB8BBCBB3298BD9D771BBE0401D93D064C42BCD43999BC0121083E1900A33D945E9ABD66AE863DA8D5A23DB67BA73D16F949BD6C5E038BFA87F13C78FC983D83741EBEA4A3883D73A4D23D052E23BD62E2C93DD20AA5BD87C00E3E72FCF5BB2CA2F33DCECDAFBD1406193EB20015BDEC3643BD844E3F3E50A30D3E401A963DCEDE8EBCD46E363DD1C6183CA00F223D9D4B5F3B820EC2BD760B04BEFAC1C53DF8F7083E06AA8BBD8CB0C3BDCF8DBF3DD94EE93DE2B07ABEC90816BE2A01A83D587D6B3D24D221BE6A9C0F3E383CBE3C36B7A4BDCF2BF33DCBA423BDB0C233BC3D0A96BC2659273ECD98A3BDC60CCBBD8A6EDC3C4C360FBE743C13BEFB8038BCB227583E63183B3D66B7523DC0FCB3BD685C2F3DA827C23DBBF6BABB58B6F23BA89141BE19C38CBD5AA8EBBC39AE863DF358123CB14E6DBDF97F3B3E6FBB983DBB752DBE963125BD7DADDB3D6B0101BEBC99363B0C8010BE32AED93D700B013D9C7FF5BD46B10C3D7D69B6BD6858423E5A34CB3D23D62B3E242F21BEFE5A32BD326643BD0AE5B83D5FC375BDBDBD85BCCDFEABBDB4E35C3D501F2D3EE6B58C3B62E912BD0A6E373DD020333E9E19373D85CD3B3ED13AD9B389BB3D3D359099BE3DF61DBEF3FF9D3CC38C9B3D52824EBDCA2499BB7F3C6FBD4FF597BC24410C3E5D6669BD0BE1CE3D749728BE6C03D2BA3007003C62FD7B3C509308BD628A503E061F4E3C52BACABD62A20C3C5BB61DBDA34CBABCD057ACBD3FE5E0BD82858E3D6BFA1BBDCDB9D93C8EF32EBE5CB2C33DF2B6CD3D5CD5A4BDDF3750BDF78D85BDD025B23D0371043D37CA03BDB062C73DEF82B3BD5A11A83DE82F523DE47F2FBDFC0EFBBB3EC88A3C24D75F3DF38CD7BD230E663D0B02ABBCE0E9903D58EB16BCC59504BD965658BD4898FF3DF86AEBBAFE2D82BD2F13A53CF2D12A3D23E0143D6379A03D45C3DE3D03B9CB3D0EDD023DCE599DBD485502BE,'2026-12-03 06:58:58'),
(19,'Tên: Bánh Quy Yến Mạch Socola Đen. Danh mục: Bánh Quy & Bánh Nướng. Thương hiệu: AuraBake Clean Treats. Giá từ: 98000.00 VND. Nhãn dinh dưỡng: Vegan, High-Fiber. Dị ứng: GLUTEN. Thành phần: Yến mạch cán dẹt, socola chip 70%, dầu dừa, mật hoa dừa. Mô tả: Bánh Quy Yến Mạch Socola Đen được chế biến thủ công từ nguyên liệu tuyển chọn, phù hợp xu hướng ăn uống lành mạnh tại The Sweet Lab.. Calories: 440,0 kcal, Sugar: 12,0g, Protein: 10,5g, Carb: 52,0g, Fiber: 9,5g, Fat: 20,0g','ef4fad59e44c3d64832f454610f5c0da99ad3358bafb11960adeb9c0e18e8e3f',0x6C5004BEAE783EBC092685BC3A94F43A994F27BD60CA6BBD30311D3E857CB73D8E8187BC0F4B8BBD419B643EE75318BE1DC704BEDB52FB3BB02AC83D303FD3BDF982983CDA5B883D7C0ABCBD95ED39BE70D8C3BC6E6E2CBD340E773B7B75673D627295BD37AB91BD52313B3DC122983DA873543C2C84B4BDE028EDBA7832153ECD54193E88F1DCBDC167FD3DB45A8CBDBF449F3D937D5EBE5423483D3D9CC8BC9E29CDBDB7743ABD2A797EBD142A69BED490C93D104134BA919099BD52603ABC1DC9923D7F50B5BD3EFF1EBE89E2983D0D4548BC9BA61E3EDD23753DD441D3BD6878193C76A1F0BC713886BD16B34E3D84BC94BD476AFA3C9D7216BE61C877BD5244E1BB083BB6BD8C761FBC7601B6BC9A487EBD48AD023CE844513DE4CDD9BD7257853CF235DD3B3F80B1BD97E7FC3C7E2D163D4623DEBC41F0E93D79991CBE4E5D55BDC8E436BBD26A323EC8F53FBD190B09BD1CBD1D3EACA816BEECDD2D3D20105DBB1FDA0ABDCAF3D13C706D543DA1E8A23DC53A843C999F50BD7B4F19BED8F084BDC1DA8CBD666CA4BDA827033EFAA033BC0239AA3DD309103D0C747EBDDDBABBBD6E6C0F3EAC46843D3093BABB7DE1BF3D98D6E13D1B262EBED6B89B3CC28468BDA06B19BE378F8EBDC250823D054B983DBA7E2DBC12B847BDCAB17DBD57A9943C8ECE08BD5E79E7BCFA0822BD4AEE3EBD65C3A73C95783D3EF03B0F0B9093633D2A4809BC7378143D16380BBE8E102B3CAE683CBD50967FBD426907BC77F576BD309EE8BBBB5863BDEBF2D4BD6884E7BDA2B6A63DE53AA93D54F1D4BDB862913D56357EBD7E397E3DEF69153DC86544BD537B18BDCEC4533DCA81DC3DFC57BF3D402F3ABDC198F7BD002BC2BD9432D0BD90D6C23D3329BB3D8402673C1D0241BD0ED36EBD135A83BE237ABDBC3E96273D81F4333D8649B3BD6DB65A3DFA27403E88D9CFBC7A03B63C78202D3D4C7E9FBC4057903C91D0473DC88FBABDB45D513E96BB213D043C25BEB07297BC083B57BE44F22C3DD27EDE3DC63C15BEBD07C33D28E8FCBCD239D03CBF1F5FBDE9C5B53D0BE78EBDBA3619BD245CD83B00FBFCBCB808EEBA281F15BD389535BC9C39C83C0827F53CFA82CEBDEED408BEA0DD32BC9C10D1BC8E338ABD7A8380BD02438E3DD50F48BD88C1E83CD04CB8BBE1AA18BD983D203D34DE87BDCC9C313DBAE5643B0A81693EB51B643D7C976B3A28A1D93DD030DC3C824F73BD603D903D92861B3E292FFC3CB07C22BE84D0068B97F423BC52D9EE3D5E5447BEF684043EEA879EBC9E9D2EBD922CA4BC1850503D9F13173E30DF6BBDD71EB2BCE8DDEABD7865803DB07771BDFE8C0EBD4F6C443E464A8B3C4C6A033E087133BD6E7A463C12F7B1BC6F2F453D13E3B23D82DADA3C2BC331BDBF889F3D12B5103EE09D083DB037C63C494F4F3DEF40B63CB46282BEDBDA84BD0EE1813D5870023EABDAD8BD59ABEF3DD22318BCB01DA1BD36F9D33DF24A5CBDFF9052BC1F8D7DBDDD550F3E5CA9A0BD28C85FBD9C59CFBC02229EBDFA8071BD98720BBEDA477C3E7C43C33C9AE54D3D5866263D920DA6BDF11B8C3D3A71063D44F49ABD20FC1BBE90DFEEBDBC774F3CB547ED3D95461DBD234CF0BC5541293E84EF01BDA453163A2E4F09BCAA10013EC41DEEBDED1E9A3C344AC2BDC30D033E57188E3D714C16BD0FC368BD3307BDBD69E3393D71D9153EF6FF003E16F640BD74886BBB80887CB9DAEA8D3DCAA4D5BD0415063DD0E181BD33D89F3C53CC513EB0D02E3D3878343D659BD23D7AE1BB3DCD8C883D7D44E73DCC4EDAB332AA423EAF0FD5BE440BDBBDC632703DD9C85F3DF4298ABDF98DDFBD89EED8BDDB66A53CE8E70E3E949976BC0DAD423E282841BE8CA4A83C5E1A81BD9F21D33CBDD9263D5D08613E60308DBBA6CADDBDBA2B0D3DBEA03BBCCCD90D3DCFD047BE5EFB99BDBF011C3D07ABF9BDB9DC883C30D1EDBD627D383C93142A3D46FFB9BC79C34FBD746157BD26D0C53D55A4183DA195A9BBEF798BBCD0E1DFBD7A31893C192BA43D181EA6BDBE2312BCCD6720BB53D2C9BC3F904EBDF222283D6A4ACABC86527D3D64F44FBC3434D1BD098B183C561C0D3E52CC693D3016AEBDC1A7543D91CF29BC44EF84BD3804E83DB5ECC53CBE53053E7046F43D1278ADBDA5A3BCBD,'2026-12-03 06:58:58'),
(20,'Tên: Bánh Bông Lan Keto Bột Hạnh Nhân. Danh mục: Bánh Quy & Bánh Nướng. Thương hiệu: KetoFlora. Giá từ: 165000.00 VND. Nhãn dinh dưỡng: Gluten-Free, Sugar-Free, Keto. Dị ứng: MILK, TREE_NUT, EGG. Thành phần: Bột hạnh nhân Mỹ, trứng gà ta, bơ Anchor, La Hán Quả. Mô tả: Bánh Bông Lan Keto Bột Hạnh Nhân được chế biến thủ công từ nguyên liệu tuyển chọn, phù hợp xu hướng ăn uống lành mạnh tại The Sweet Lab.. Calories: 465,0 kcal, Sugar: 1,5g, Protein: 15,0g, Carb: 11,0g, Fiber: 6,0g, Fat: 40,0g','83a3d31f6bb8c4f7070162e4406576f5de438ad09b1f735f8c5c0f6bef1e3c9a',0x3677CFBCD52ABB3D779B5D3E596002BE4BBCE5BD34204CBBA291603E6088943CEFB0CF3C0750AA3CFA2F7E3E240D41BEDEC51DBE809FEBBD13A4E03D9E2F01BE703E62BDC7D2AB3D669017BE824581BE96CB443E494ACB3DC27A873DC109863D798F663D594DF1BC63230F3DFC2FE33DE73D143DF1C35DBE0BAEC2BD1B83723E1FC801BEA64C26BBCC9D023E72AE2BBD6E35B9BC74B927BE84E4523D6990DCBD7C3B823C90FFFFBD0EA1D23DE90C6EBE0460B33DB49F353ED29C66BE6480B93D5A86E43D36DC4DBDCD6A14BEB679193C70D4AD3D1C830B3EEA73973DA27F8EBCA8ACA8BDC252B13D4AEC863D4308D2BC0C9E51BE4DC9BB3DADD905BEAB468E3BF5B9823D5ED40BBECB468EBD2DFDB4BD6C66C8BD1273063E1E089FBD42DF02BEA89118BB4859D33DF0BDE8BDC7AE973D87D8C5BD204FC2BC2327D93BCA6697BD6269EF3C7288D33D193BF43D6ECD70BDCC52C8BD7086353C2E9AE6BD3E13683DD23D93BCF2682BBE278209BDEF78993B3C81153C58CAA83DC6DF58BEE1869ABD4058223D03F5173DA384F7BDF2E31B3E28739D3DBF1CF63D83CDAC3DFFEC98BDA32C01BE8AAF7A3C3A26963BBC51A7BDBACB6C3E507781BCB3F45EBE3A36393CA98C40BDECA72BBE3EC7EBBC2331153D60499D3D2228CDBD7B93463D0A4581BD22EA97BDD2AC93BD8BD1283DE8A89BBBBAFEF4BDF022A6BDE1E4013E7A89E20A3C30DC3DC76879BD09ABD13D6FC4D3BD3CC0543E7404E4BD62FE17BEAFC0AFBD43BE18BD4ACA56BE123902BECEE00BBE919150BE960ED1BC5A11013E0A3B7CBDEE98233C7CDAE0BDD758AD3DF85F373B8DA2EFBD3017CEBC94E30C3C4465FE3DA62BFDBBE8A672BD4A8B94BDFB52FABDC68D30BDC14AD13D94330C3ED3BFB93D5A236ABD797FD0BD756859BEB6AC013DCE66B6BCF8230ABDEB2F2DBE127330BC58F4143D7388FCBDB0D62B3D534B20BDACCCD0BD9CA7013D459B9DBD5EB050BD5354153E7E869D3D16A52DBD6E7C0CBC1D4C61BEC0C2053BDEA5D33D02C69ABDBB5B843DEECCA9BD23F9E53BA2D435BCF422EC3CE782FE3C736F19BDED1A583D9D8012BE0B691CBD12C794BD1691873C9E8EDF3DB7FC6E3D3CF408BDEFA196BD784A44BBB254E93CB65625BDCA86CBBC6859043D6EA2A73C1C86A93C0DBA183E2CD0293EC6312FBDF2DD4DBD543036BD5BD14ABDA81A31BCD60C5D3D1A11C8BD4BB70F3ECD6FC83C9EBD41BE976FB33DFC37D33DAE2CAF3C8D9A5CBE46E6E58A8665CF3D67E9293E851612BD8AD2203E6E7EDE3DF629903C7C0FEB3DCAB842BC588F0F3E629A98BD4BEF13BC07A5CDBD19050A3E78C6993C4481843DEA0FA83D0E60FF3C3E7A4F3E183CBBBC354FEA3DB9E799BDBAE0023DAD34C4BD207B2B3EAF0D90BC46CA353DA80F983DF81CD63D4E548BBD8CD057BA169AA73DF8AAC7BDEF67B4BD3F7E7F3DC5FD363DAE47CCBD32AE4E3EED15393DEEBFE5BDEEB059BC6A9CE03CC325533D05B91CBD3C28A6BBB87012BCEEFF7FBD8D2F883DFD955ABE0A9041BEFE7D3A3CC7CD843E1AF6DB3DCB1E333DF24B4ABDF63F9ABD2A08B23D2E1EC4BC5A4B42BDC4A7E1BDE63681BD19E6E0BD3FD3143D4273E1BDFE50B3BD25C61F3E29C5C8BD723D42BC790017BD5B73053EA7A138BE2244AFBC4527A4BD74C4E33D108AAE3DF231A4BD42B9C4BD1290A6BDC3FCDD3DC5668D3D9BCA4CBD60E679BB96CA183C072AA5BD9023103DB1600CBDDB0BBD3C1AC8F0BB8460043DBD1AC93D5C849B3D1E5FD23D07F4553E82B7EEBC7D38503EF3DB0F3E64F0D8B38390193E7CFB93BEDECFB3BDA429FF3D3B01403E98D4BCBC02D3C13D2A574CBDFBF0683C00600EBC4E124B3BB2884C3EDDA66BBEC8E8C43DF2E602BDDCACBB3CC32D16BD06C22F3E5536113D9CD614BD922C393CF2FA223BACF0133DEA85D23B6400EDBD3792B23DC5C6353CAF7DEB3DAE55E6BD61054FBC8055FDBCA0BE6B3DD9F3FABDB68EC1BD60282DBA2CCDC53C0FE2E4BDF40AF23A962AE4BDD48F1F3EA115333CEE0C47BDE010D63D18E81CBC8CE1B0BB3F6F89BD5DD8B1BB4E778CBD724B4D3CFF34E6BC02A6C0BD4620983CD1E0273EEDD9E6BCA9BC47BB00D702399487F83D063580BC68BB383A243064BD197F6F3E2EF5CC3D04C137BD1377813D,'2026-12-03 06:58:59'),
(21,'Tên: Bánh Tart Trứng Keto Không Bột Mì. Danh mục: Bánh Quy & Bánh Nướng. Thương hiệu: KetoFlora. Giá từ: 145000.00 VND. Nhãn dinh dưỡng: Gluten-Free, Sugar-Free, Keto. Dị ứng: MILK, TREE_NUT, EGG. Thành phần: Bột hạnh nhân, lòng đỏ trứng, kem tươi whipping, erythritol. Mô tả: Bánh Tart Trứng Keto Không Bột Mì được chế biến thủ công từ nguyên liệu tuyển chọn, phù hợp xu hướng ăn uống lành mạnh tại The Sweet Lab.. Calories: 430,0 kcal, Sugar: 1,8g, Protein: 12,5g, Carb: 9,5g, Fiber: 3,5g, Fat: 38,0g','8b9b59316cc9eb3a58e11f3195624b4a5cca2cbd6269563884534993b3dbc309',0x3E5CE9BDD1E2EB3CAE59063EC0DC6CBDD92B04BDB63A313D81312D3ED543113D67C14BBD1F4DDCBCD759943E659050BE4F2D49BE817CFABD78F3FE3C185CB8BD1D9D023D5E6AE13D439FFCBDEA4174BE3E2D143EB434593D38DF2E3D55EEC43D710402BD508E51BDBD87BD3CBE65EB3C89E8C93CC20D82BE6792F5BDF830A03D586AC8BC371E96BC0FB2D03D7E6FE23C1EFD27BDA19237BE9B2CB23D3CAF45BDB4E73ABBA02A11BEE4BD9E3C9F8B7ABECA9EA63DE9659D3DA88329BE13AE6A3D4310663C3D55E1BC8DDDEABDB6BFC3BCD426783D427BD73D44317F3D62D491BD710E97BD895D4E3DA002903C254B01BDC4DDE5BDEF18B53DCE4121BEEC66DABB9AB0F83C024305BEA6073EBD264DCABD588FD6BCF341293EFF516DBD6088E1BD1245833D9A90EB3DE0C3B0BDF3684F3C990E42BDE586233D01557DBD563726BD9485D33C3353903D8CDD193E07EADEBD26DE27BED8C8C83C932506BE2EE39E3D642C0BBD05F193BD4222933DD8077DBC21AFAA3B1ECB753D54F136BE27A472BDA81B05BD524F96BC8CC89EBD859A583DB52392BB7A8CD63C0F741D3D639DACBCC6EF0DBEF4F10CBD7C23B5BC184950BE646D0B3E5DD1CF3C82EB02BE4CD19FBB3C7809BD799D0DBE94D2CDBA6E4DD4BC76DE723DE1D507BE550DA83D8CB4433DF7F882BD8F799FBC4D3FF23D8AAC68BD3120DEBD5FE4C6BD22B40A3E963BD50A26B8B53DBAFBBCBD60BAB13D38C905BE8882153EC8DE78BD556A39BE79630ABD5EB0EBBC7F3FCDBDFFA1C0BD4E010CBE9223FABD5E932C3CF224863D6803ADBCECDE903C4BDC65BDB2DBF43DE2B4D1BC83C6EFBD0868463C780A303AB4259D3DA768A6BD74558EBDC57A66BDDBFBB1BDD07D30BA48E5AB3D6BD4E23DFE0A6F3DE912563CF98B8FBCE4A568BEE2629C3D244025BDF26E89BC678367BD24D19C3C7E88CF3C12D8ACBDFA59403D730806BD626EB5BD858D8F3DC250E43C1B56A7BD7F6A1D3E43BF1A3CB7EEA0BC5087C4BC6EFF1BBE881E91BCC3FA2A3E80785D387627733D628193BB3752953D404AE63C88F8CFBBF5E7203DCB0F783C0AFDB73C0BDF0DBEB8CBA5BDC9A51ABEF218AEBCC003343D2AC6C83C3E42F1BD4DBDEBBD9E1A663D3D6D813D88F09B3BE051BCBCDCAC453D6CFF4ABDE76BF2BC6AC7063E02BED63D34A9B4BDA621353CD47DA4BD94215D3C2198453D51894BBD21A4C0BC8E6E2F3EC882483DC6B447BE7D522D3D1A16CC3BE881123BB9EB98BD7C40E38A726B1F3E7215083E5802CCBDF192143E10B0BE3D2CA9C03ABED1643BB5B8A03B460C0D3ECA51A0BC5BDC273CAF90A2BDE6A9973DEE08713D4ECACB3D0347903D1CB6B9BD4EC74C3EB19195BD841BC83B9242EDBD23253B3D071521BE4E4B3E3E11E2A6BDE4256A3D5942243DC4EE1D3E8F7262BC6220543D8CF0823D50515DBE900EB4BD30329B3DEFB7BD3DA3E8D2BDF325DC3D2057A8B9680025BCD0B06C3DB48891BD44AE753DAA90693C7B9812BE18EF38BCE0C411BD00E5813CBE7535BED38BB9BDBCADB3BD064F673EEA8F133ED2C60C3D0C85493AE8A24DBDB5FCBB3DFEEFF9BC08488CBAA5F88ABD4A5D80BD0456FFBD708E59BC005D1B3D32E2C7BD230F0D3E806C94BD7E0B8F3B560C21BD88EBCA3DB9463ABD8C798DBDAE1DC4BDDA3DDD3D8404F63DDFC97CBD0674DABD9D20BDBD790BA83D00767B3DA83C61BC9BE0213DF18D0EBD5A5E32BD2BD7DA3CB63ABCBC48307DBC1C4472BC093490BC5C11193E6CC41D3DA438EA3DC12A113EFB6DB9BC1B0E543E3034293EB244D9B3B6C73C3E8F2DB1BEC13950BDAC71123E985A2F3ECC101C3C112A363D264BE6BC80B83DBC10464E3CA316C6BB3880643EECE055BECD9A2E3E512101BDFD51A23C4EC7BDBCF216593E78A5913D831A52BDB6D8C4BCF3A8F73B46F3293D9CCCB2BD64299BBDD69FF53D7D40883DD997F33DB95AC4BD7603BCBC92B0093D2DDC8A3DEE3B88BDECED10BC3089573CD906933D157A9DBD3E846B3D5A000EBE3D16393E4B54813D19C8C43B409B933DC64F88BB07AC8FBD681B64BD78BBB5BCEAFFDA3C1279C5BBD0754CBBE16D11BEC88F393DBCA5DA3D7B6F423D5FFBDA3C468A91BCA227283DEAC388BDBF380CBD5CC50CBD739C4E3E2184B23D84F6773D2A6CCB3C,'2026-12-03 06:58:59'),
(22,'Tên: Thanh Granola Nướng Mật Ong & Hạt. Danh mục: Bánh Quy & Bánh Nướng. Thương hiệu: NutriBloom. Giá từ: 105000.00 VND. Nhãn dinh dưỡng: High-Fiber. Dị ứng: TREE_NUT, GLUTEN. Thành phần: Yến mạch, hạt bí, hạnh nhân, hạt hướng dương, mật ong. Mô tả: Thanh Granola Nướng Mật Ong & Hạt được chế biến thủ công từ nguyên liệu tuyển chọn, phù hợp xu hướng ăn uống lành mạnh tại The Sweet Lab.. Calories: 450,0 kcal, Sugar: 11,0g, Protein: 13,5g, Carb: 46,0g, Fiber: 8,8g, Fat: 22,0g','c9ae79dd413be2860ab47858a4fd751b26a4c6de13a3163e59166456832adec4',0x1BD871BD9D9F743DA3D57D3DFC290BBD3C1AC8BBDC5D233C273AF33D7192E43DEC58833D7FC87EBCD91F5E3EBE321BBE169CD5BDB3E5BCBDC71F813BB8CCC6BD98BACE3BA089333DB4F804BE26066ABE7F06DA3D43BD223DA2EE81BB8BFDAA3A50A2B33CEA5609BEFB104EBD5C5D913DF05ACF3D5D1A9DBD1EAE07BDF8204A3E0A5DBE3D21B2C23BAFBDD13C9E04C3BB66A3C6BC495356BEBFB49D3DBEC82E3D9CBAFC3C4E3657BD4B2C26BCFDA883BE5CCAB63C03F3043DBEA6EFBB1581AEBDC4B0B23C3D4E983C4E341FBECF57BD3D13C4F13CB860063BE4B824BD675B9BBCC33FD8BCDA4199BCA24BF9BC91D4913DF83FC6BD382BAF3C774098BDF1C266BD2724E53D7E3D62BD20B136BDA61A1BBD0C3361BDD0B7C3BB99A58EBCC8018DBD9589A43CFABEC63D435ADABD1517133D8CBC3A3D803BCFB9A4709F3DE9C0A0BDECC307BD58CFE73DEC9D793EEB835FBDEBFFDCBD5201E83D83950DBE12CD683E58C6C23A1B615DBE3A84DE3C0844A83D46DF823DACA10F3EF81DE0BAA4DA68BC2BE8DBBDC57AA4BD7D6F03BE2D7DE63DB05DA33C00AD693D886AD53D769750BDD84F37BEEC85AD3DED8D14BD1E78A7BD47B8073E40D0D53D4EEF72BDE562E73CE03543BDAC5C34BD2F09E1BD9A9500BC3465E73DA24A96BD0ECB0CBE6C4928BD1C5A503D05FD52BE7EBF5EBDE84965BDA5BDE8BDA770DBBDDE28F33D6CF60A0BF25F193C30F7A23DAC8DED3DF450EABD8682F03C78B786BDF5E605BE667041BEFFA9ACBB1CAC393DA0DA0EBEF364953C210E3DBE7BA7363D62945CBD0B8AD9BD2A089A3D63AAB1BDB54C033D363A50BDD2350FBE8E13333C656E79BD029A703C7218A43D2703C43CD22433BD0CA303BE866310BD7EB51C3C5AC2463EEC15BEBCD2414BBD68C40DBDF49A67BEC09F9DBD4270B8BDD4DCAE3C9BC571BD600D423D96C1F53D0AC8843C42DC2D3ED984BA3D2EDF413B30E2573B06AF013D4B7D893C3AF13E3E83930E3D58E8AABD1AA604BD7CDF32BEA823BABA3BC0CC3DDDB806BECEE392BCAB8B19BD964A633C0398EE3DBFC1E53DD51728BE080258BD65E1113CFDCB7DBDF8E96FBDFF6C0DBE10AA94B8DCB17A3D63E2733DB10A53BD404780BD94C7B03C9955703D58B6BABD3FABB5BD09EB583D4014843DBC82903BA780CB3C1E55CF3DBC88593C740E4A3C947A2EBD82B1B1BDB346CE3DA3531EBD9219863D5AA2A03D88BF483B509448BDF764E13D7BBEB23DE9851F3D59B209BEA603F88A4FCC2B3D46D1073E9B971EBE90EA123ED86ED03D1CA728BDE919FE3D16FE47BD604C19BC7C8F0BBD7711DD3D30A45FBDEE2D783DB826B6BD33C4023D9AF71C3E87C7EA3D399A413EEA21C4BD845940BD1D9F80BD299C373DF72FDBBCCA4D00BBD65EE0BDBC92E23D44FAB83DD3FD2ABDFEB4C2BDED32063E45AC933C439040BE1203FCBDC675543DF10E2E3EE0D119BE080B293E526B03BD4DA6FABD0E28403D6034ABBDB7FEC83C8737E13DD878063DE3CDC8BD718C3E3A4A899FBC8B0713BEEEEAD7BDA48084BDCF56273EA512833D92E9C83D585FD0BC42E8B7BCE9BA173EB433583BB19284BD6B0A58BE4010D2BDDC7F80BD541D6A3D8B6C10BD00F3F6BD003A0C3E754B8B3CD47401BE42AE88BD2DF03D3D8A7695BCB95B46BDE7418ABDD48CE43D570A6DBDDCA0ABBD6220853C8EC19DBC26B2733D5787873DDD38573C8E1F54BDC43C5ABC0E8496BDAB08D23D80EAF0BD2B4A273C3FB64BBDD3789E3DCA48633E2D060ABB5F0E09BC40F0733D3A58B23D247CBE3D8FF0193EE038DAB339CB573D2F268BBE705A00BE282E8FBD0C42A53D0FE2A63CF39B0FBC04490EBBCEF2683B50FA153EEA1589BDA9E6043E9B2639BE341CEB3C4F8320BCAEEBE13CC8BF94BC2651883E51ACDD3CD085B2BD42F9283D603313BB345B28BC32B797BCEE660DBD904C403D5B17CDBD11AAD03DC43D1FBDB236013E99F5BC3DDE11B83BBABF17BD3290E1BC807FC6BC676D5C3C5A84033D7457AA3D34423EBD6B45743CE66DD73DAC6B8BBD92B6AA3D6847A83C7410573D17B65BBD4E8B493D4C0E76BC12345C3D6EC79B3BBDC70CBDAC3C86BCFDDB733D30B7383D841993BD92B2A7BDC264203B90D6DABCB8FD103E74D3983C3A27BF3D9836AF3A9E5F9EBD2E0D34BD,'2026-12-03 06:58:59'),
(23,'Tên: Bánh Quy Protein Bơ Đậu Phộng. Danh mục: Bánh Quy & Bánh Nướng. Thương hiệu: AuraBake Clean Treats. Giá từ: 125000.00 VND. Nhãn dinh dưỡng: Sugar-Free, High-Protein. Dị ứng: MILK, PEANUT. Thành phần: Bơ đậu phộng, đạm whey cô lập, bột yến mạch, stevia. Mô tả: Bánh Quy Protein Bơ Đậu Phộng được chế biến thủ công từ nguyên liệu tuyển chọn, phù hợp xu hướng ăn uống lành mạnh tại The Sweet Lab.. Calories: 435,0 kcal, Sugar: 2,5g, Protein: 24,0g, Carb: 26,0g, Fiber: 6,5g, Fat: 24,0g','e2c2abe7cd3a4e6a4481d91221e49a5ce55f463ce95c408416a030413488c4e1',0xFE8716BE5EA99CBDABD9BB3DA0FE34BD3024A6BDABEB4E3D5074173E0FD7CF3D6092C6BA1CF9F7BC1220843E13B03CBE48FFEEBD347683BDB762C93D4CF7A1BBD086833D537DA33C6F4C07BE88148BBE7A8E2A3DF97A3E3C2B78263D5A1CAC3DAA10A2BDD29FD4BD5ABA1F3DFC39D23CC9F7723DA4F24ABE1BE98BBD6654973D661BFA3D4ABBDBBD2576C13DE9FE523CCD73A93C52B38ABE0A80013E32463ABD8071E13A06AA8E3BC825EA3A58B28FBEE5DB3F3D16606C3D2CD210BEC6A59C3DF7F1F03C24CC96BD89270DBEDC8533BBA7D1D5BDDA69593E2CA3943D9DB7B2BDCA9EC9BDCD46033D29345EBDCEA6D53CE964A0BD28B6CC3D9AFA77BDDD72C4BDDA2C023DD46D0BBEAC7C81BD10C8543AA2B8C33C1D9DB83D4B27DFBBEE92EDBDC4DF00BD55C9823D6EDD03BD5D034F3D52CFB7BCE23C553BA35AD53D44F5F5BD5D1BB7BDE0BE663CB0893F3E386C81BD9A589FBD5D76903D5A003DBE773B8D3D8E8429BD3956C8BDD8CD193B949EFDBBE979AC3DB155373D16ADDBBDE4D914BECB82CBBC25162CBD1A0789BDB300C63D39EE8B3DA4F1C03D42450D3EE157CBBD2A35EABD4128BF3DFC7C1D3DCD2DF1BC96B32A3E4818D73D7D588EBD30B0AEBC1B05683DD3738BBE9DCBDEBDB9E1B33DA675B73BB88FCCBDD9BB70BDB650B6BD10AF4FBAC9B38ABD293DC63D9C4740BDF810D7BD08D5FD3BDD6FB53D302AFD0A1E52C83D44469FBD492BD63D9264A2BD62F65C3DFEA888BCF33ED1BD4321623D18CD9CBDF494A0BD688D4BBD5EB697BD1EEF9EBDE8BBD63C4FE4543DF233E6BD541C623D921A4DBDAE5A333D9819AE3D781E00BEDD87CBBCE0E559BBD95E183EB8881D3EEEDBACBD87F317BEA0C0E8BDF636F5BDC4EC7D3D3692723D4926143C99FFA3BD0A1B14BECB6087BE06BBA2BD36F471BC106F51BCE67F2BBD10DFA6BD4F9E923ECACE0EBEE4E18CBCCD59AD3DD86D9ABD5ED53B3DE202673C5E2902BE216E1B3EA20171BD586B6CBBFBF6C1BD487163BE8AB8363DC340BD3C84F820BE46004D3D16A5C4BA6BF78C3D4F28BD3D3233973D5BEAA3BC38B663BDA858843DFC39FFBDAE6E19BEC17BE2BD04A4E13CB3BD4E3D88E2FA3CEB85ABBDF2F13BBEA23A2D3DE98AAEBD85DA98BC9244D9BD065CCA3DF078B6BDEC1B513D3653F33D1F29B43D7011F1BC5167BDBD8A647E3D68D018BEFE7DE33DAA5FA83C8584C4BD4F037A3E381A943DCE5632BE78BC923C90859F3DAD28A13D427033BEB17BF28A5032863DB14B523DE190E1BD6B2E203EB884E63DCC9B01BD0263273EB897423D6A464E3EA71CD7BDA6F3843DE32DF3BD5543DD3B9EF714BD8C50813DA428843EEEDCD8BC50854B3ECACAB3BCBE058E3D20F9A7BD08380A3C068B083C8113683D1A9795BD5406513E7C3C9F3DACE94C3C230EAF3D313C363EBD78D83C56AB4CBE20C6E6BD36F7963D08D78FBC11DF25BEC086383E98CB31BDD482BDBD02E1253D4986A43C8B655A3DCC77A5BD08C9BA3D629A92BCCEFAC8BCC0126C3DB91C17BE537D25BEFC8862BD62B4853E90412D3CC1151D3D68CBBF3C0F482ABEF176D43D107140BC3DBAA33CEC55C1BD6495CEBD18D208BE3089703DF72949BD15AE86BBD508F83D0C37913CC9C8D53B40B2FAB9BCA8DB3DAD8380BEC15BB3BB255714BDE970253E109F8E3DF9330F3D7699883D1318EBBD4D5BA83C5B53493D2D7B803D53C693BD0D53DCBCF2C3A7BC8CF9FD3DBD3ED5BD78E2D23D9282AEBD0C21433DF16FE43D1699E03DE6AFFCBC88662A3D6CB2A23D1E6BFC3D1833573E48DDD9B33C19453E576FAEBEFF0E44BD367AA53D64E6B73D957C38BD7842B9BC2F1F16BDEEAB783C8A9B203E68B524BDDBC65F3E3E6C88BE259C4B3DFCEABBBCEC18BE3D141956BCCCD57F3E5DB8963B13C0ADBD58263DBD63BABB3DB2D54C3D7293E9BDC3BF12BEAA40003D783366BD09926E3D1EF6E5BDFC6D27BCCB97FB3DE4914B3D489142BD5DAE0BBC49DE313E241B14BD0AF9F6BB25D93EBD38BB2CBE50C5D53D55DAEC3C032B5FBD6CB2AFBC2FA8ABBC293B91BC69E100BEBD2DAA3CAF6A5C3DE6A96D3DA85DD33CE04FF3BD4D302E3D569E243D20AA653BC0D360BDD3343DBBB851863C56AAD9BD1E5A4C3D325FACBDF43F603E3EDCD23D56A9AC3D865781BD,'2026-12-03 06:58:59'),
(24,'Tên: Bánh Muffin Chuối Yến Mạch Clean. Danh mục: Bánh Quy & Bánh Nướng. Thương hiệu: AuraBake Clean Treats. Giá từ: 110000.00 VND. Nhãn dinh dưỡng: Sugar-Free, High-Fiber. Dị ứng: TREE_NUT, EGG. Thành phần: Chuối Laba chín, bột yến mạch, hạt óc chó, trứng gà. Mô tả: Bánh Muffin Chuối Yến Mạch Clean được chế biến thủ công từ nguyên liệu tuyển chọn, phù hợp xu hướng ăn uống lành mạnh tại The Sweet Lab.. Calories: 290,0 kcal, Sugar: 8,0g, Protein: 9,5g, Carb: 38,0g, Fiber: 5,5g, Fat: 10,5g','ade079b74ba6aa54dd89a749827b92d951586e4523a1bfcc6d7938f9dea546eb',0xB4D9D7BD319A6BBD83AE463E52CDADBB005272BCB5D4B9BC64C6563E48BCA13B0E0CDCBCFA5494BCC94F733EA1554FBE9F23B7BD690D86BDEADDD5BC713450BDA2CC763D2011863DB9A88FBDA0E728BE7CE9DE3D10AF85BD0C19163EB58B173E418D57BD1D70C1BD55142D3CF0D260BD18CD7DBDFE8DB2BD60C41F3A667E493EFA2D5B3E86174EBDC5D24D3D60015EBDBDB7F43D0606ECBD3569013E7AFB993D6A00B7BDE8FE87BD19B9013C966C7ABE05D2C13D24B6743D022AA8BD9EF7ADBD3DEF74BCDD0C3E3DBE8800BE5C57B73D585810BDD6B7EA3D88BB593DD69BFCBDABF26BBDEAFBA3BC9EC9983BD4EE573D580344BE5C57253D32961FBDC8ED3DBC8697F03C539837BE42AAD2BD880CF7BBAC1B86BC86E2B93D1CD1F6BCE1866CBDA3FEB33B51039DBD149811BE2235E83D6757873D70B2CDBC216ABFBC3E8E07BEFF2127BE4AB2C13C18B83D3E9637FCBDE518CEBD7A28DD3D4676D0BD6BA1373CC4B06EBA6B3C15BE450655BCF33C113D0C8DB73D864AA13D7C60E4BD62650BBE2A57C9BD602CF7BB053F15BED897EF3D96B350BCF47FF03DA5E5883D687826BE23921ABEA8489D3DD8A42D3D025420BEFF07B13DEECF3A3D6E3E7FBD712D18BD2D9691BD8F618DBD558FD93CB2E5D9BBAB82B23D3E6FE8BD012E68BDF8B48A3DEDAE82BCA8CDF9BDC6941CBD6CE768BD036854BE8C88B4BDC6A1643E0B90F90A97D9463D56D66FBC9382B33D1DE938BD45F1353E88217CBC702BA6BD752E353D998200BEB3C6CA3D4E388CBC6E6C74BD50D91EBE36B2AA3C0439943B60BF7EBDE083463DAD3A12BE34CCC03D1010273C86B7DABD4803B93A46BF85BC25FC823D4DAD113DA26BA3BD4A3408BE3294E4BD6D6284BC4666973D75F11D3E625E163DD0585B3D5A2E30BD88DCA7BEC666C3BC994AE23A443B463D841BDCBCA3DE2D3D20A96A3A0894E9BD6A067E3D18A8F3BADD2D8ABDA0924EBAF6E915BCFD73463D05946B3E7A7F593DB8BBB5BDC03E3ABD54C4F7BDCED7013DE0856E3D34AA07BE0273A53D3CA458BDC80B6A3C5F233F3DD43EBE3D7ECF3EBD0C2313BEE8CFFBBB621B04BEC217B4BD0A62CCBC9BED573D8E7DDD3DF960AE3C2810BBBD92EAB5BDCC6308BEC16FFDBC72AD27BDED6DD7BDC8CE933D50B866BDCB2E6D3D1488FD3D0EF7523D108F1E3D7DC6E2BD8004DC38468E8CBD5748613EDFC6073C652EC73D7AB7173E2AC49F3DB55B2DBE3B917E3D08EE423EA1C76D3C55A213BE01BCE08A3669453D42CAF93C8CB732BED019803E7D98443D4403493D3A07C73D1ECCB5BC5AF8F93DFD7386BD06333F3C9476D2BD3026203D395771BDB500D63D3269563E3431FD3CD2B9503E0EFFB8BD3A6638BDD952803CB4EADA3DF0ED4EBDE2F49E3DC10121BEFBAB123EF3B8D43D7990003D521F863C0CCE123ED41CE4BDE68B80BEC32FD6BDAE01063EA609023DE24541BE54FC023EE2D9BC3C17501DBE0B64DB3D24CBE6BDAC6CD73CF89D82BD78E10A3E45698BBD1AAF153D026FD2BD80F739BD33A3C4BDBF14BCBCF44C103E95D40ABDE26AC73B1C26053DFDB8C1BDAA8A593E31238CBDBB4283BDED1709BEF775FCBD0C2D8FBD1A290C3ED97ECEBD6B471C3CA883F53D7683C93BACBE4B3DD41B1B3BCFC7D63D73C181BEE99C91BD3DE0AFBD9136BC3DB218A8BC4ADB7FBD7FB4D8BCCA0387BDBEE6CC3C1B76D43D3564B83D4ACBC1BCA138C63C488585BCF2CE2E3D4D947BBD55D2C63C78FC88BD578E2CBDD31D823EDA0CAC3C4278F73CB6D6123EF22B013E1FDDACBC0C22C33DCB0AD9B39ED41C3EED55ACBEC68A21BD68CBB03D508FDF3DC95CDCBD56F2A5BD1D84933D6A70E7BCBFD7123E9E5596BC5474473EA95955BECEE0893D9604273B7B89F03C83EE093E0170803EAD3D163DAE11C6BC14F88C3A8D07723DA8D1A83D14030CBC2A730CBE6411F33DB405B3BDFAD9BA3DC9261FBE4A27363DD676023E8449293B13840FBD4C5304BB04CC1B3DA228FB3BAEFD4DBD835354BD322742BE9BC52ABC766C4D3D095485BD7262D23D6C9A8ABD66D938BDDB9DD2BD306DDBBA24C182BC4D44A93D06FA063EC95121BEA22D5C3D2DD79C3D240CB53D18E697BCC46877BD0158013E029D38BE4D0CB13DB5D42A3C752C693E104DFB3DBCA3693CE1F524BE,'2026-12-03 06:58:59'),
(25,'Tên: Bánh Quy Dừa Nướng Keto Thuần Chay. Danh mục: Bánh Quy & Bánh Nướng. Thương hiệu: KetoFlora. Giá từ: 100000.00 VND. Nhãn dinh dưỡng: Gluten-Free, Sugar-Free, Vegan, High-Fiber, Keto. Dị ứng: Không. Thành phần: Cơm dừa sấy, bột dừa hữu cơ, dầu dừa, La Hán Quả. Mô tả: Bánh Quy Dừa Nướng Keto Thuần Chay được chế biến thủ công từ nguyên liệu tuyển chọn, phù hợp xu hướng ăn uống lành mạnh tại The Sweet Lab.. Calories: 510,0 kcal, Sugar: 2,0g, Protein: 7,5g, Carb: 15,0g, Fiber: 14,0g, Fat: 45,0g','0187b538d61fedda1e165e926ae04df9d356f4308db85325a1d19b8c181551e7',0x95E030BECC95AF3C5EC2C53D242110BDBCF8DEBDE055213D11AE3D3E10FFB9BC19C353BDEFDDAEBC8F83A13EA7B137BEED8040BEDF516BBD2E22603D084495BD4794CE3D4E82093EA5FA03BE42BA90BE9C7D4C3EF179C13D85BD4C3D29A7113EA862983CC999DABDB4E7B0BB3242D33D4D354BBD493B27BEB9EBC5BD540F3D3E842C933C95537CBC8324DF3D62647FBDE89030BD04556FBECCAEC43CFF7DE0BC3D9AA0BDD58935BED8A1813DF6478DBE3C15B53D9615813D3FA10FBEDAC2B83DA3930F3E04D794BDA1A5F0BDD7AD1A3C1EF507BDF301893DBF2CD93D8E1B97BDD342EABDCCB32A3D7A18AEBC12B88FBA1C2FDDBD7C93C73D457325BEE0DFF33D28C58A3DEDE7ECBD0E914CBDA06367BDB05258BE7A8F293EB4C15ABDFDEA03BEC43C8C3D0351783D68C307BE809FEC3CCC2CE63CE602BE3C937F743C9475AABDF72F623DF2D68A3DE543853E44A02EBE7F1413BE886C6EBB2BAF9DBD1F37F73DFD6C80BD00DC28BEE0633F3DCA216F3DC3667A3C166A563D300A03BE08551ABD195BB4BD670CB7BDB59194BDD6FF543D249AFB3DC610033DC811E93D84A3A1BD9328A3BDBF938C3DF8D5CC3DF6D02CBE2364723E035EAF3DD95BB2BD0E1F6E3D67AB49BD6C2A4BBE006A8ABD27236B3C38CB033E4D2BB1BD062EDE3DBE6C58BDAD9204BE199AEABD9257F03D0E5789BD76D1EEBDDC8FFFBD8860AF3D1AE0D90A4556013E3C9F39BD101ABC3DC66D18BE4D8E153ECCC926BED5EF04BEBD8495BD6CAE1BBED92D00BED70AA5BD782A93BDDF4EA0BD0C97A83D673D473D0EE590BD3D6EBB3CE6B99EBD7396D93D8592F33C8CC7ECBD48ABAF3D6238A93C13C2FD3DCC42C9BBE255A7BD67E5C8BDC188AFBC842C883C10ED9A3D911B7C3C48EA0FBC7FD02F3C7671C0BDAEA382BE45F0003D71EF24BD6A57B3BCB43142BD441D773CBC07853D4FA298BDC611833DF6480B3DE6198ABDF675593D51CB70BCD68DAABD2D02603EB8CAB93D6BECD2BD95E8D1BD448389BE7F2667BD0EBCDB3D0E396CBD3A1C7C3DE43385BBCA30C33D52B03BBD5E59D1BC830178BCFA4FDDBC83BD91BD718328BEE2F38FBDCC9F04BE134C393C8855C23D18596F3D6775D3BDBF67F1BD5205E7BCC4C591BBF0F8DE3C273DE4BCC47D183E749D58BDC622733D76A3DA3D5059333E0A0203BD1528283DD024A4BC5026BEBDD70FCA3D7A8343BD4DA400BD1015283EB62204BBFE7618BE01F4953D5FBE113ED04B60BD804DD5BD13E3D08A207D003E3AE81D3E30FEB2BD506A533EAEF7903D6617C6BCB0D3E13C757007BDE463513E6C2BA1BDFB9180BCE0CCDEBD0F5A1F3E6474C0BD7BDE113D04E9A83DAE5B063DAAF02F3E404E9FBD9A252E3D863383BDAF966C3D19A1B6BD717F7E3DD0FCE7BC1570823DC6F9E43C06AB473DBF6EC13C89985A3D63E95B3C153989BE2BFF11BE9595DF3D689CB83D221CD6BD5600EE3DFA14D33B842292BD282CE13D4060ECBCE0AA8E3D52A75FBDCE7ECFBB545491BD48AAE6BC26AA0F3CB67733BE9C5520BE962E9DBD2804693E6AB8F93D7560893C8BAE303DC4EFBBBD44B2993DA04AA83D5907DE3C0C44E6BDE66073BD66D891BD4A305B3CFC670FBC468D18BE1AF2DC3DE617C43D75E30EBD5671B4BAEF9BFA3D13D68CBD9A6215BDDF56F0BDA6B01B3D1AC6AA3CF8F70BBE73ACB9BDD552C2BDF051D63D4EE3183D069CC83DF5091E3E20E883BD90DC3CBD8230AA3D12DBD4BCDDF7543CE31D8CBC3C052EBD7E1EEF3DFCCD973D4411853D62733C3E5827B43B4C804D3E8841D63D4307D8B34782263E2858B1BE0A0BCBBDA2E7863D617B333E5A25953B74042A3DC0C497BDA6D28A3C5198E63D79C1F33B785C3E3E80FF7DBE191DFC3D7687F5BC5A44DF3DF84D803D6CF1173E9F79DF3DA8E551BC9F25D4BC0F7FD93D7693F23CF8FCB6BD126101BE18CC263E732D753D180EF63DFBCCD0BD100C82BC122F353CEF8EAB3D585F1DBED7DB0DBD1E0D29BD9DAA153D5CBA18BD6D0F703D2032AFBD3ACB8E3D4CF73F3DB032203CEB3B783D4E650D3D5CAE73BDEA4189BDBA6A7C3D640BE53C4CEAF13CBB22EBBCA67C05BEA788DC3C3F9C243D925B473DBC6188BC400FE8BCBCCC7D3DD020D2BD208C55BBAEB872BC30A4763E68DDEC3D8F24B33C6C4E143C,'2026-12-03 06:59:00'),
(26,'Tên: Bánh Brownie Đậu Đen Socola Healthy. Danh mục: Bánh Quy & Bánh Nướng. Thương hiệu: The Sweet Lab Signature. Giá từ: 118000.00 VND. Nhãn dinh dưỡng: Gluten-Free, High-Protein, Vegan, High-Fiber. Dị ứng: Không. Thành phần: Đậu đen xanh lòng, bột cacao nguyên chất, dầu dừa, mật hoa dừa. Mô tả: Bánh Brownie Đậu Đen Socola Healthy được chế biến thủ công từ nguyên liệu tuyển chọn, phù hợp xu hướng ăn uống lành mạnh tại The Sweet Lab.. Calories: 340,0 kcal, Sugar: 9,0g, Protein: 11,0g, Carb: 36,0g, Fiber: 10,0g, Fat: 16,0g','bca3845e6799da96bdd0ca22317f6da5406c3c735d0256bc69e5e4e43de2cd4d',0xCB8C8FBD6C89C4BDD8CB4C3B0E1E9BBCB4C8EFBC78FDB0BCC4735B3DBB3AFE3C4BD127BD8D109ABA22BF263EA5792EBE32DC40BEDE95F0BDCBDDC43D3C6293BC8C3D823D5638B0BCAA1C25BEFA0E61BE7FED6B3D8FBE313DA0D2D73BBD404F3DE376C1BDE10503BE0221B73D90D251BD2288E33C39C317BE731ECCBD886B1B3D56011D3ED14925BD55DB863D5640EDBD7CEF8F3D08AE57BE5C25873CED978FBD3D5701BDDB3224BE614DF9BDA1E515BE01FDDB3C2E78B73C3D5789BD244E883C7850D43CF58109BDA2738BBD4B1508BD5C6DEEBB3BFCF93D99DE043E1B3708BE1D70DEBD0D17B73C51EA223DAE4E8C3D13C1843DD98F763D8DB7D3BDDCB2F3BD53F0153DCAE594BD421575BD65B896BCC2FFEBBC1F0199BD16D4AA3DEE8A0ABE961243BD6129113D5F2613BD5EC3823D66E431BA01C8753D9205D63DDA475CBD8E5937BCAA91E83C9E087C3E3647D13D72F74FBD64E97A3DF342FABDFE59ED3D3119C8BD842DB6BD60B78C3D80F10ABDB55020BDBFF3893D069465BDFB27FCBD1EF675BDB1A9D8BD0F4B34BDEA45DD3D53960BBEA0ABA73D710A103EDE26963C526324BE527EBF3B4EE1B9BCCA8926BDF175663E9CBA1C3CFC9DE23C836CB13D3A7A0BBC9CB0383BA047993A8CC28C3CAE8E333DD884013C4EBCE2BC242B6FBD67B1A43CD8BAD63CD0869D3D27119FBC33EBDCBD6CFACDBCF2113B3E77A3E50A0C30B33D3B24D5BD14385C3C2EA5A3BD627A963D6637ABBD164765BE7786A8BD7FC99BBD14C278BDE78F27BCB0A708BEA91CABBDB702C13D3D09143D74DD17BD7623A53C274896BDCFE30A3EBAFF283D365043BD6FCEACBCAC6F8E3D16B88C3DD7CAF03D2D13E2BD684C96BDE9660CBE5C8494BC98FE313D9F1E043D21603FBDFE590CBCEC1027BDAE8B79BE0CBF4F3C90E1113DA26B663CEFAC06BE2E114B3D7563623EF01F373A4219643D9A645F3CB7731ABD8961EDBC3026C63CBC300FBE969F3D3E9D6C803CF43103BE7E2A38BD9EB92ABEFED444BB32B28ABBD5AB91BDFE20E03DB0012D3D47DAAF3D84F7513CA41A6B3DB48B87B95E2EA43D4CBE773C8052903A4B7FC1BBBB9646BE72FAA03C52437EBDA8D61E3D117EE0BD9845BBBDB485583DED54F8BD3E8C8CBD8C4338BE7C7BAB3CB244423DA61A2E3D0157973C5A070B3E0035FD3C46A5FEBD4F4D213D7CA230BE6E324A3EBF241ABDEC3F5B3CE800033E5300E0BCCECDA5BD17BBA93DAA4B0F3CF46E163D1893D6BD4865E08A700AC83DAA599B3B691321BDB9E3303E0C9ED13D0C73DFBC0F5FDB3DC81E543D92919F3D740EFE3CDFD4193E06B448BDF352F7BC4A28393D2AA35C3DC4844D3EA73C9DBC046E0B3E008ED3BDC1608BBDC6EFADBD0E83BF3DEC69893D865B48BDA57F9DBDD446BC3D8ACD0A3D5174D33D9D654D3D48A174BC85409A3CE9AA7DBD9781A0BDE0EDE3BC131F4B3DF5D9C7BDAEA25B3DCD08813D5C4859BD0A92913DE4A9553DC891593D7C428EBDAA15DA3D35343C3DDF559EBC35BCD03CD3D81CBE00E84FB92A39BEBCB862933EC660B23DC2CE0A3DF6B5703CF6EA3CBD2CAC6DBBA8CFF73CDA7E85BC5DD952BE2F249FBD5CC91ABE05D2923C7D24C23D6FD61CBCDEDE273E86AF313DF635BBBD2DAC543C8A03303E5E75A6BD8AA8DE3A190AF8BDBF580C3E7369AE3C0AE6743D892293BD45C7ADBD6E2B943D88063F3D63A2983C80A7EDBDF5DDCDBA7C06DBBC71FBB13C5405E03CD6ED36BC3E2D32BD25D6483D2B595F3EF894503D3A3703BC95EA9B3D3CF0823B1522F43CF25CFF3D575DDAB3723D023EE2CC9CBE958F05BEC7260E3EC565DC3DC2D546BD7ABFFA3C79E482BD5901573D1881053E692DA8BD7CB9403E65505FBEA221CCBA770E03BDC0B153BC71A1903B4001B03D8881DA3B3EEF7ABD6EE74BBD12208ABC0826163D4D86E2BDD70894BDD48D9EBCEE3DE6BD10422CBC25AE1DBEEA0B1D3D13D8D33D7E1FD83D42BAA6BDB25DC43C2AFC053E4C7B7DBD09F789BC6024D83D46E1A8BDF6C1223CD4771EBDE297B6BD0E369E3C491BD8BC23E741BD954588BD3A33A43CB4D7B43DFE92873DA2F2CF3CAE72B6BD190608BD7546153E4A9E9E3DAE6A09BE4681813DD6F49E3C626B45BDFE36993D9188A9BDD2FB373E103E55BC0EE225BD8381CFBD,'2026-12-03 06:59:00'),
(27,'Tên: Bánh Quy Hạt Chia & Mè Đen. Danh mục: Bánh Quy & Bánh Nướng. Thương hiệu: NutriBloom. Giá từ: 81000.00 VND. Nhãn dinh dưỡng: Vegan, High-Fiber. Dị ứng: SESAME, GLUTEN. Thành phần: Bột mì nguyên cám, mè đen rang, hạt chia, dầu ô liu. Mô tả: Bánh Quy Hạt Chia & Mè Đen được chế biến thủ công từ nguyên liệu tuyển chọn, phù hợp xu hướng ăn uống lành mạnh tại The Sweet Lab.. Calories: 430,0 kcal, Sugar: 5,0g, Protein: 11,5g, Carb: 49,0g, Fiber: 10,5g, Fat: 20,0g','4293362681f82b7c6864723c68476b720cb37e8ddba5e3420e3118ce7ad02c95',0x1510F5BD202EB63AAC4CCD3D496F57BD2982D63CA4F9AB3DA3BCED3DD8C0A73D061CAC3D38AB103D50669C3EF41548BEACDD0BBE3EAB89BD1D98A03C95305DBD4E4E33BC74837E3DB9393EBE81FE81BEA06083BCAF32063EFA58663D795C833D58541FBCEE09E5BD488C1CBD2E29E33D61EC853D3D160CBE8D31AA3CA366393E4848C43DAE7696BCAC803C3D9F5BA43CA8AA9D3C8A1F70BEF8DE1A3EE97BAB3C7041B3BD34CD99BD3019E6BCDF7796BED07A793D28C0663C95BEC0BD91D4893C44EF1E3DC61661BD4FB5BABD91A5EF3D89DB2FBD9411D03DB4075ABDFE66133D80C4AF3AF6EA2E3DBB8A22BCE255533DF2B1CEBC772C9E3CAD16D6BD1F8238BDC4D961BD12AF45BDEC0FC8BDFCBB9FBD10F0D1BC2601203D031581BAD1250BBEDCAAECBD7242653DD57A60BD8B1843BA8812F4BAABC7ADBD5099B03D2E8BC9BD6EC903BE9AB8623D8DC72B3E362600BE71AC0CBE499F1B3EDB1938BE4F211A3E69C2BCBD487704BE124895BC4384813C7348123E65F9A83D943AFDBBB6A5AEBD384CB9BC7CC56FBD17FD0BBD39B4F93DB0B93F3D5BBA8C3D448E3ABD25878DBDEE990DBEC169D23D62989F3D8FFDCFBD3480603D8F99293DE0B602BDDB182C3C2E8639BDC98F80BE0850EFBDB5B99E3DDCCD933DC7F18ABDB81F20BDEE7D16BCED6B52BD7E0FFBBD98E921BD1EB79FBC2568D1BD5544E1BDD69A0A3EC7A2020B56BE2E3D98600CBD984BDA3D133554BD1D5DC33DBAA3843CFB4AD9BDAE0997BD61C10FBE5E96A2BD4FD214BD4087BFBD86182FBE2CEB9C3C9DAF2BBC8B3F86BD3AE3023DBC4574BD5EB9AEBCD26DC5BC0C64EABD7C4545BD7617023D8267A73D16641D3EFA6C28BD2C1894BD81EBD1BD4802D2BAB7BF363DFEB4FD3D58202B3D0E491CBD1480F3BDA38369BEC4FAEABC5FDE653B7AF2D53CDD4746BD86D9D43DE834823EF0C3CA3CED25543D8C32843D1F0E63BDB2C7C03D8251393D11009FBDC445333E4ED3F9BC66451BBD85D516BDEEE152BE2261A03D3BD9183E3C9F53BE2059DC3CA9C7A1BC8512363DCF95DC3BAEA94A3D246EA9BDDAB837BD7294A43CB6B615BD24ECFFBDFCE99FBDDDD7533CFAFC833D06A6A13DF6A91BBDB4CA01BEB4A4EA3C46A34C3C9C43AB3CA54884BDA547DC3C7AD7A2BC04889D3DD2CC993D28D4BB3D8F4AC63D50C984BD007202BC81A6B0BD8EB5723DAC481BBD3BA49ABD554E003E06BB453C0628E1BD0CEE4F3D34F5113E32CE9BBB6EDC31BE4E40F88ABEF6933BAC22183E9A832CBEABE1EE3DF88FA83D94B368BD2ACAD33D8A449DBC51191D3EC00A66BD3E78353DCAC2AABDC297B13DB5D2C0BCAAA95C3C0A7F323EBB5ED03D2F95333EA58EFDBC8C112E3D6D3EB7BD2AA9EFBC6EB5073C4CBEB5BC838669BD64CAC43D9447563D9A71653DA0ABE73C9E90D23D98DF9F3D4A6768BED0162ABE0178023EB683843DEC8CECBD8547A33D5C78D83BC6E79CBDE28B9E3D0DCB7DBC0DBFA0BC28C5F33C7C9A3C3DDA558EBD09A0AABD299AA63CB30220BE37D232BE81B73EBD525F753E77E7B93C47F0573D1F66F53C5E2831BD1C02E53D549C4D3C0775143DF8B5D5BDD74BC1BDD5CA75BD541F283D5EDA2CBCB79EC8BCC468E03DE878573D3DBB80BDD486A1BCD0DE003EDF9034BEC7FF9F3C356C0BBE2B2DE73DA240FE3B203297BCC678A03BA60EC1BD355FE03DC104C83DDB0FB93D242FB3BDF31646BD324EACBDC23DBA3DD29EAEBC19331A3D0AD0ABBDF873123D70B31D3E2763C83D55FAD6BCD043CC3D16769D3DA80F653DB8294A3E7D84D9B350BA243E2922BEBE327754BD53728E3B5BD8CF3DBE59F7BCB3BBD0BB72DE13BD243241BD23000C3E7C6A103C6068093EDEB851BEB7787B3DB68FB43C9735C53D390618BD49A24F3E869D5A3D192A10BED85389BD7C31F53DF4A2403D531730BEA49233BEEE8DD43D9F4BE6BC4A68B53DE008F1BD40B04D3DD9151B3EF88F803D85BC0DBEF66DCABD446B963D28CEA7BD685662BDDC106A3BCD5E92BDD4F8AC3CF8BCC23D990AB33C68CCC7BB8CEA583D36948B3CFB0C99BD2A489E3D1C15C8BC7A2C213DF0E757BBC216A9BDCFB7EC3CDFC3E83D6882423DE79D24BEF66D883986324E3D64CA65BD372D393D9F9AA1BD7142023EB4F3BD3D6B0C96BD6C13C3BD,'2026-12-03 06:59:00'),
(28,'Tên: Bánh Cracker Hạt Lanh Phô Mai Keto. Danh mục: Bánh Quy & Bánh Nướng. Thương hiệu: KetoFlora. Giá từ: 71000.00 VND. Nhãn dinh dưỡng: Gluten-Free, Sugar-Free, High-Fiber, Keto. Dị ứng: MILK, TREE_NUT. Thành phần: Hạt lanh vàng, bột hạnh nhân, phô mai Parmesan, hương thảo. Mô tả: Bánh Cracker Hạt Lanh Phô Mai Keto được chế biến thủ công từ nguyên liệu tuyển chọn, phù hợp xu hướng ăn uống lành mạnh tại The Sweet Lab.. Calories: 490,0 kcal, Sugar: 1,2g, Protein: 18,0g, Carb: 12,0g, Fiber: 13,0g, Fat: 41,0g','361609d610b88f50982087b8f7ff0fcdf5fa3dcaf0a2ba98de211000e74c28b1',0x2F67EBBD1D9D653B7298523E7D4599BD2629CABB2970603DC47DE23D2601D53D1FBE99BD84241D3D08908E3ECC3847BE9BFE1EBEEAFAFEBD94BD5C3D7CE909BED48390BD2E11D13D42CDCDBD357481BE5E443B3E1741863D7A3A933D85FF0B3E12B832BC1A042EBDAD95D33C4277C63D753359BD54D13BBE5A402FBD4F18683E1D81BB3D0FDF01BCB1FA703D3F04ABBCD418373DD8A215BE9279863DAAF024BCE8D654BD794F2EBE918A643D5EDFA6BEB04FAB3DE68F983DFC11C8BDA39A123E6925013E602EEF3CCF92E9BD41A89D3D189AABBCE70EC73D1E5BED3DA0BE52BC975280BDC1972E3D9245CE3CD0002ABD3DED98BD8B201C3E781716BEFC06B03D12E4C23DD3F942BDF88C0FBD4C4331BE250B03BE4E0DED3D5D71C2BDAC113FBE0C16B13DA7A1583BA41136BE21B13E3D96F91EBD0FD87DBDDC6F4EBDB06CC23C34D780BDE4703A3D7D877C3EBFE61ABE82372FBE2D64243DDC1908BE578B8D3DBE33273BAE0D46BEC289CDBCF5B8783D36A12ABBC869763D24D0DABD33B913BD27D26DBDC615DCBCD79130BE8869C63D2E31793C4F7B7F3C3D8EFB3D3C20BFBD8F1025BE387CA3BC65A068BA1A9823BEDB7F2C3EAD2B9C3D061E87BDD7A0153DA1021FBD230C3BBE88355CBD3B7981BD00AF793D91E720BE58FB463DADD8CD3D0EC9AEBD8EA1B7BDB5C4E13D06435FBD5FB518BE0E481DBE85F74A3DCAB8C60A7DD69D3B04274CBDB48B203EF4FC07BEE67B333EF65B77BD79B330BECD3F8CBD3387D8BD4B06F3BDD83AB7BD505E95BD9E8834BD4448463D14F3BB3D8365C5BD12BDF03CE0AE45BD1A5E8D3D7004E4BC4A6049BE2836D0BB21A3043DFA2DDB3DF63913BD195B33BDB492D7BD2C4AF8BD0C659B3BE4935F3DAED9E03D391C153D3A8B1E3DD22C0CBE035C88BEB31C5CBDB96F8EBD4987CFBD45DE16BE57C4813C148CE0BC7D1028BE7168123E06129B3D26EE9FBC3C68FDBC983DBDBD595F38BCF8BC5E3E32A29D3DA5B9C3BC7084B8BCAD9895BE48E1BCB9C703DD3D2669C53CCD1208BDEA324BBC58F0C83DE4E4983DCE08313BFE891E3DAF4D943C281021BD156E9DBD642E82BD54BB7DBDFCFBDABCEA76D03D196B1B3E39B2EDBD7ED979BDF832BEBB8D3B023E525FCB3BDE8D9CBC71E3CC3DB3678CBC3E518E3DD319D33D46ECF13D04B061BD97E3BC3D3D3F35BCAF8571BDAB0CA53D9A18CDBD1F7632BD62B32B3EE65F583DAB44D1BD6F325C3D30AB7DBC330650BDA67BF2BD27ABCF8AED0C2F3E2E7C9C3DEF2C15BED5D2103E6A5D143E9CD6A63CA297343DDCBCE0BC4E382F3EAA3C17BE94F8253D08F784BD91D8DE3DF8388EBD2350AE3DBDFE813D7B78943D35C67A3E056D75BCE16CE13D6A1363BC9345843CAF2626BECC19743D3D924FBD4DEABD3CE5BA4A3D8733C03D582820BD3682213E58D79C3DA0F606BE1144B2BD74D1CB3D884AAD3D31738FBD4817973D3418ABBC841558BD60FDA13D787685BD2BFC833DCC79C0BC4E57E6BC5852E0BC7276C4BDE60CC93C37A341BE2C343FBE125344BD66575E3E883BD23D3894923CE46C2BBDCE93A8BC9234F63DF18FF6BD324B7EBD91D2D2BD57EFA7BD5120F7BD1ACFAA3B6E9410BCFAAB7CBDBBB7203EB19090BDB86AF1BC3E84E6BD5A59E13D6BC7A6BD966D623D979310BEAACB8B3DCE13D83DD83489BDFD71B2BDD7EC02BE685A473EE647383D34AD9F3DA847A23D0E6732BDF0D38FBD3889CD3D091AE43B60242EBD2402BC3C27B80ABDAED8233E98A184BCB95C7B3DF7402E3EBC3F64BC30BA0A3E1A9E4B3E6CDDD7B35CB2443E524895BEEF9CEFBD4A33E53D24EE353E1BA9053C82D0843D524F04BE4BCDB5BDAF8B1B3D1C1FAA3D80DC393E6DC787BE9646BD3D0E73153C76DD6D3D3EA6FA3C9921853E7E242D3D24143E3BF68C75BD0CFBAF3D8955DB3D8E0BF6BDFDF80EBEA597263E58958E3D16899F3DB60BCFBD6CDE673DFB51353D7159703D5A9DB5BD816A34BDC896E5BCC9CE873DA3130BBE14E5963D3E77BFBD716BE23D3F34D43C2C8964BC3853F73D52B903BC888831BD16B1B3BD94F8233D8A90E03BF8FA9F3C031DD6BDB6B29DBDB50CCA3DE45F633D88A9663DF37D0EBC6981BE3C7010D93D791702BE7A2B50BD0C3B17BB97F25B3E5A46C03D5869A7BAE0A4C7BC,'2026-12-03 06:59:00'),
(29,'Tên: Bánh Quy Gừng Quế Nguyên Cám. Danh mục: Bánh Quy & Bánh Nướng. Thương hiệu: The Sweet Lab Signature. Giá từ: 51000.00 VND. Nhãn dinh dưỡng: Vegan, High-Fiber. Dị ứng: GLUTEN. Thành phần: Bột mì nguyên cám, gừng tươi, bột quế, mật mía hữu cơ. Mô tả: Bánh Quy Gừng Quế Nguyên Cám được chế biến thủ công từ nguyên liệu tuyển chọn, phù hợp xu hướng ăn uống lành mạnh tại The Sweet Lab.. Calories: 405,0 kcal, Sugar: 12,0g, Protein: 8,5g, Carb: 58,0g, Fiber: 7,5g, Fat: 14,0g','730954d6d3b7a16b044dd89acc94bf961d73dd356ae151c06d749f19455a469b',0xC1923FBEA5941ABCF02AD63C0D644CBBA45500BCF6AE793DB5A02A3EB5B5013ECFE96FBCD0C28ABD13398F3E2871E6BDD40D06BEAE0682BB2EFA66BCD5B448BD231AD7BC025B303DB3E9E7BD7C204FBE877C7FBDCE6F4B3D6438C53D06A0D83DCE8414BDFFCF0EBEDF2218BDA955283EEDC13E3CC520EDBDC84C23BD84A05A3EAE9C253D1AE69DBB833EDF3D0FD77DBD2F26803C61064FBEA042D83D2C080E3C5BB171BCEACFBCBD5A7F693C607D54BE6B51213DFC9A813D56438BBD170F1C3D326A193D8A360DBDD60915BE66E1183D8305FABD74D3B43DA468A2BA78BCFCBDEC24AABBCBE2DA3C14C493BC1EAE25BD5C304EBCE8149A3D60093FBE4A20773D9E5726BD613BAFBCF62F63BD7DED16BD8BB240BDC0C9C83D2F28E23C34080DBE23AA6DBDA4BAA53DEA21C6BD82E6C73DB8163FBD3B8BD2BCD953F93D52EE22BEE22B2ABD72CB113C6BAF313EFEE8B1BD123C06BE7EDA963DC396CABD2694CB3DCEE354BDA8C10FBED6D3F5BCC2B9C63C6CB6583D15AB8E3CC72625BEF9E49DBDB05F84BC5437A3BD4B2A59BDA92CAF3D2A54653D67740F3E3A7584BB43C846BDB2B2E0BDAAD0BE3D1D1D363DDE01E0BCA6A1F23D8FBFEDBC5AE51BBDC4C1A33DD8C3C1BBC60964BEE8FDA23C870B8C3D0AB4143DC898A5BD3CE680BDC73485BCA03D39BD2E8511BE68C71ABD921EF9BD3CD0D5BD2ACC41BDC885013E87E6000BC3E30B3E692FE43C3DF4913D1C9417BD307D273E3394D4BCC68BD2BD7B5B7FBC87A932BE36D3173DF2B933BDAE9811BE7555FBBD1845533D6474883C284B453B1634873C2CDB8DBD88D10FBB3218A03D27D0C0BD8896A2BB91BD913C3B81F73D305EEF3D29E7BD3C39F30BBE38E925BDC36A26BD5D1B173D541BE33D9BA205BCE17438BD19FEA7BD59E675BE3D9E2EBD57D183BCC87985BDA8E1853DA051BD3BCA408B3E390E073DA592B33D90DB143D47572BBDB335D23D50A254BD1ACCD0BD5FC7413EE90ED4BCA66503BEBAE607BD10A342BE9A6A1F3DCA7EA43DD805FABD7EBC793CED8F8C3C9B8FB6BBC628A3BC423DB53DB464A9BCEA67D3BCB26B9E3BE9E165BDCC55A5BD0DB46EBDF316143D78241A3E2FA1183D11559ABDB8D4ECBDE26B2CBDA4CFEEBD00A3A13D92CC53BC420CBE3D7F23BBBD03ACAE3D2B4392BCF9E888BD7FC4AF3D364C97BDD0E8AD3D2F3AAFBDFD91813D6AEEB83B5ACBBFBD6F61873D2C915D3DA30716BEA0B05A3DEA9FD13D719731BD606F4ABE41ACEB8A5D005E3DBB2F073E230518BE8CCBF23DB020AB3DA26F58BD6AD5923DF0EA2D3DC378593E72FBF5BCAB1FA73D53C69ABDA76C7C3DF5E88BBD2AB1963CC402BF3D2692673D0074F23D16F7C43C7A25863C46619DBD94FEEA3B269D103D1A216B3D9FC22CBBAF52223EFB5BAD3D68D935BD0C86F23DFD504C3D9CF6B03D5F5521BE57B0A9BD0571A23DB154223D07B2D9BDA8BF8D3E0C8CDE3C06D4FCBDDFDCB63DBBB7013D69F3293DE4F86DBD53EBA23D91023EBD4321B6BCFC95AE3CAB05EBBD49344BBE0BB0ABBC747D6C3EE227403D751924BD8A9D463DCDFEE2BD6F92BF3D1012B83D06F219BD522F00BE93618FBC05B928BD6ED8FF3DEB67BEBD191194BD278AA83D17F3853D16961DBD4CE0253B6DCFD33D09076EBE9295F63CD15FFCBDE7E39C3D08BD593D3C7BB4BD840545BDAC26B9BD84057F3D58830A3E5A594B3D3AA729BC1E4F1FBE92738FBD9C0A293E4A98FC3B75E1383CDE70D2BD0A7DB23B77B21A3E64811F3D01C4383D52C0863DAF79A93D46118D3CA441BA3D835DD9B3535C0F3E7A9A8FBE81B86FBD562C35BDB4929D3DAB1272BD3D19AEBB6C2ECBBA9D2D96BCEBD0163ED6D68B3DFAD89B3D422155BED4C8353D1CFB31BCCA7E933D76CE653C59121D3EBE4296BCB4E8C8BD8FA394BD34AB913D7FA4DEBC44BF23BEF4D609BEAE93923DD1FC3EBD2278E13CDD1E97BD5C5AD63CE11AC33DED716A3D912C32BD47D128BD6DB4F33D04E34BBC190D83BCAF1C61BD74DE3FBCECB92B3DD475873D5CA726BD98E1E8BB4600333CB3243EBD3140FFBD9823CD3D5D0934BC02FD903D0CB89FBC7CA8EDBD195F0BBDF850A13D66AB69BC7D71FBBDE09F31BA2CC1A63D140DA6BD280C813DE599ADBC8A9C7D3EE186DB3DD7A90EBC7B56BDBD,'2026-12-03 06:59:01'),
(30,'Tên: Bánh Ngói Hạt Bí & Hạt Điều. Danh mục: Bánh Quy & Bánh Nướng. Thương hiệu: AuraBake Clean Treats. Giá từ: 76000.00 VND. Nhãn dinh dưỡng: Gluten-Free, Sugar-Free, High-Protein, Keto. Dị ứng: TREE_NUT, EGG. Thành phần: Hạt bí xanh, hạt điều vỡ, lòng trắng trứng, stevia. Mô tả: Bánh Ngói Hạt Bí & Hạt Điều được chế biến thủ công từ nguyên liệu tuyển chọn, phù hợp xu hướng ăn uống lành mạnh tại The Sweet Lab.. Calories: 485,0 kcal, Sugar: 3,0g, Protein: 17,5g, Carb: 20,0g, Fiber: 7,0g, Fat: 36,0g','e51e35c2a8c3dba40413d5261c23e79208bf553f50247f8dc1a06622edb9efde',0x1A6A8BBDC088B43D1F60523DBC7763BD78ACFEBB2D06DD3C07B1073ECFA9F63DC0103C3D4CC2AABB772C803E3FDF47BE04A9EDBDB9B9E7BD4683303D0AD791BD02728FBC6815793DE9832CBE8B1575BE3F53223D48C09E3DB204733CEA4F023D412612BD8520B8BDB3FEC93C88FDBFBC4A6FBFBBD2BD3ABEE0457EBC03A5253EDD76FA3DB16FC6BDE448433D823AF83CA850C8BC04D937BEB15F0E3E023B0EBD5B0F813BF708A0BC89F6FCBC302EB7BED045563D6850F23C37512FBE7B13CC3C9A486F3CBDF8E23CCA9B81BD183D6D3CABCC69BC3850143EFEF4813D4AE504BEB8D306BE8E28AE3D783719BDBD1B703D3F410CBC11A9073D74A8BABDA41395BDEE36B8BC3217E6BD98AC9ABD2715C8BD4136ECBC2FFCCF3C1ADBCDBC744DBEBD86C6A33C416E39BDB65524BD68B2B93C9D04363B68364EBD85F4DC3C9E7C70BD7E24E1BD6557503DDCFA693EB6BC39BD2200A5BDB864173E065634BE4589193EFE1794BD9C1C1DBE3DC8193D2E8F243DB834A23DDCBF6A3DA46733BDF9DFF3BD62625DBCA42C73BC6543C5BD7E3DDC3D47B5A13CA4A6193BEB9A843D09919CBD042A50BEDCC75D3D5897253D444CE2BDED5F063E1EB36D3D56120BBE86A7DF3A991EBF3B64144BBEB0C4FEBD14942E3CB420093D7A51C4BD36C03ABC43700C3DAB6138BC9622AEBD1DCE6C3DB0370BBD31CBA3BD4053883CB8151E3EA672CE0A6A74833CC736B53B786B423D1B86B7BDC026AB3D6AD6403BF4E617BE8D788A3BAD5BAFBDFD1B86BD1FED71BDF70EE6BC24FAF8BD4785ED3BE9604F3DCAC0A1BDD8A61D3D26043DBD9CFAAE3DF3DC10BCF4C517BE9415C8BD7D252F3B88D1C63D253F963D98A9C9BC98C581BD7E98C7BD5226B5BD8AEF7F3CA6B1143E139B3F3DD8563ABD77DE15BEB0C95BBE5621AB3C75093DBD75CC313DB3B1FCBDA760F33CFCE8323E0B8CA2BD7C32953C0D4EC03D67D114BD7D709DBC113FDBBB2F666CBD4436623E1671753D505558BD5CEDDDBC55C647BE3EB4393D7D59733D815B1CBDAC6732BB40125838A3E8993DB4689F3DDF28B73DA4E6B2BC103B2ABC6043F6BA905A5EBD141789BD6DA2C8BDC01BBEBC755B5E3D9A30893C343741BD668103BEE5679E3D07F7843DAA44653CB46347BDAE2D013DFEE0E03CE266BF3D14BE8D3D304DCC3DA4F7373B587302BC278ECEBC9F3FBABDBBF8533D9BAEA3BD37A298BD707AFB3DFF0A843D9419BCBDAE7F7F3D164025BD7485293DF3EC9ABD53C5CF8A19CA053E7F7F103DCCB8F5BD95D8923DE18AE13D6CF4BA3CAB08953DD36B29BD1426023E55DA8FBC1FD1B83D8CFC5EBD0532873DDDD8333DAB260A3DC79B0E3E27532E3D2A154E3E46DFCBBC3A6C953B08DC78BD7E941A3D6DD3E0BCB69BF33BDA8F07BE2CDC113EA1540C3ED2E1A43CE0C077BC5F13093E57562A3DE4FD0BBEEAD5F7BD1E039F3DC5C35D3DF32D07BE0FBE463D8C16C33C7243D3BC28FA063D3DAD96BD08626C3C20FB80BC844B103DA37B0F3DF0C491BD22E2833D1D6507BED461CEBD114372BD7AF9393E5E202F3D90082F3A6D2F45BD2A907BBDA40CE93DB891A2BD4D844ABD2C2BA2BDF41E29BE16B081BD3CE27A3D879FD53BA9CF55BCF8F4FF3D638FA93C85104F3B203FC5BD76EF3D3EA169D9BD85805CBB46DA19BEBDED1C3E06E9143C5E55BCBD518D40BDB6B5B2BDC643703D86F9EA3DA8FCB0BB1E21AEBD62E5A7BCE5733BBCDA79043DA8B788BDD0B4223B16687FBD1112C7BCD05DDF3D9CE34C3DEAF9FEBCEAA4113ED8B8003CE68AB43D9C153D3E3624DAB390407F3ECB0C9FBE6F62CDBD8922053E0406BF3D1A3F7EBD949CFDBC796D0EBD6A521CBC8233013EA3AF10BD2D382E3EEE478FBE4B0AAC3C8129A43C159F303C1D6B57BD340D863E2464E23CCCB284BD0E417DBDAA11CA3DE87A9B3DA94B30BE4263DCBDD5122FBC34930D3D30124F3D1EC12DBDA0A4853D21AAFF3D1734003E23A752BD7CE1AFBD823C8B3DB921B2BD5A8A66BD2BE1143DF33516BEF0C32C3DBFEDAF3DAFBBAEBC76E7123D5BFCCABCC1794ABDB00B9FBDD4DCE43DAE470C3D68CAA23D0CBBA6BB1B9472BDEDE7773D3DC7A53DFE613C3DC22161BD5D4A4A3DEC59483D1EDF88BD104E923DFE9016BDAC56C33D08CDA53A8A75423CF46FB0BD,'2026-12-03 06:59:01'),
(31,'Tên: Kẹo Dẻo Dâu Tây Hữu Cơ Thuần Chay. Danh mục: Kẹo Dẻo. Thương hiệu: BerryZen. Giá từ: 79000.00 VND. Nhãn dinh dưỡng: Gluten-Free, Organic, Vegan. Dị ứng: Không. Thành phần: Nước ép dâu tây Đà Lạt, pectin táo, siro gạo lứt, vitamin C. Mô tả: Kẹo Dẻo Dâu Tây Hữu Cơ Thuần Chay được chế biến thủ công từ nguyên liệu tuyển chọn, phù hợp xu hướng ăn uống lành mạnh tại The Sweet Lab.. Calories: 280,0 kcal, Sugar: 24,0g, Protein: 0,5g, Carb: 68,0g, Fiber: 4,0g, Fat: 0,2g','6234486713195396afe638c2f98595932e3bbee98aaaf10079490263751052e7',0x36A13CBEC42CC23C0069D5BC97D4F4BC2A86E7BB7F99633D57B62C3EC673313D662D37BD14EA99BD383CAB3E60E410BE64F933BE3C9609BE9963C9BC08C636BD9C13193D24F10B3E07C559BEDBA93ABE3A628C3CEC6ACABAA0CE73BB97CECB3D29A6EA3C282480BDA1E97B3DEE0F933D1FB7ECBDD67801BEC46B74BC14CD663E2EA9303D737D59BC677AB83DB22F71BDFCB286BBA1176DBE5015633D0CC19ABBB030A1BD553589BD1A5037BD500235BED641FD3D932AA63CE5AFA1BD16B62B3CDEABDF3D1DC38ABCA6A625BD61580C3E5F5C20BDB334F03C5FF5BABCF14CB9BDCDA4FBBD5477C63DECFB28BD7E85A03C30A289BD688D563D0036CEBD73A9213D3FB6653D6C9B62BD0AEE723D0A5C92BD61CB14BED666B83CC2444C3DD73FA8BDCA00D93CA51D383D7DC555BDB5BB833DFEDE373D76C3F6BC0F1C6C3D95F455BDB5DE933DECBD253EE6AA4C3E1480B4BDD0F780BDF46D423DD711D6BD1E85393DA7F008BD231CFDBD6C8A803D4CF09B3D908EE1BCE2FC90BC3902BEBD4A1D97BC3C1498BCF02DA7BD5E4CABBD8C79063D3877F83C4994193B0BA3FF3C1CE123BCD60092BD76CBAA3D00DB8E3DEE3E02BE7458293E52A2CE3DF44E583CB9E5773CFE7EC4BD19604EBEA846B8BDA027A0BD9628883DF402F1BDF24E0F3D10FD0DBDAD6E89BD2595A6BD84F48E3DAC2F29BD10AE25BEF2365EBED15A5F3EA4100D0BFA25EC3B623D9DBB6774C73DA85332BEEE4D023E6A3836BE5D3C20BEF68AF3BC5A8D85BB510AE7BD285635BE8C7D57BDD2046BBD6C2B143B75AA24BDB9A835BDAF799C3D3338D5BDCC70103ED57B913DEBF114BEF93EED3CC859883DE15B3A3DA050273954C92CBD38B0BABD2D9BAF3C022F903C37F02A3D3FB2C73DBB9B80BDA4337A3C25F43EBD57D25FBE4426D5BB719B82BDE2D78A3DE0011F3946B6D63D84734D3E68D02FBBA512E83D3816293EDEF52EBDD43BD53C3372E23DC404B0BD46C6DD3D3BE55A3B9DC865BEF219DFBD26B988BE8751BBBC1967DA3D4639E4BDB9DBEA3D67B1793C2DFE3F3DBF263C3C0D09923B451872BC94CA65BDC3207DBDDEA027BEA292F5BD1A9F10BE4776653BB4E2383E49C47BBD847803BEAC14B6BDD80EF13CB252B4BD2FA43D3D6013A1BBCB001B3E6A8244BD7225BC3D88A7C93DD0EC203E6E3FBBBCCEE42E3DC155CB3D0832ABBD222D0E3ED99FD2BDAADA85BCCEDB363E042FD63CA6DDE0BD355EB13D4654D93D3A89EEBDE750023DC40E068B7C52323EF0E37A3D0D444FBDFA341E3ED59C683DF8D0D0BCE5A5EABB0EEF5D3CCBEA473E9C6392BC965FB7BB361922BE07E9F53DAA45B4BDFB6F8ABC0794843E4CEA9DBC04815F3E88C193BD0A0C053D24D6D1BD328B603DFD02BD3C71D524BC6361E53B8CE5A0BCABABCE3D751E89BDD591BA3D7CE0F83D9755373CC2759BBEED90D2BD7C913D3EFEF8113D64868FBD16FA383EDD7F1ABD9136FCBD9D7E2F3E96B9FFBB0C8D343CB6D454BD44255DBBC98363BD7F5A9BBCD4E2C3BB907A84BD31B41EBEF0D6393C68A0A23EFFEBB33D939FCBBD274C7FBC884DEFBB72EC1A3DCD04DE3DF364B7BBEC2433BEE235D8BDF84F66BD2430B8BCACED80BC00F8F6BD6944B53DF972143E54E30EBDFAF9B53DA57DD93DD147A6BDE070F6BAE2EE79BE3FDCC53CE4B6B6BD6E2802BECB2EB3BD3263F4BD22BEAF3D018B013EFC08C03DF61F7CBD31781CBE618B8FBDC25F6C3D605463BDCE32CE3C10DCEDBCF4FCC03C5376E83DD3D8F13DF6259A3D3B0BAA3D7DF9CD3D6476593E0C251F3E12C3D9B31CAC343EB61B94BE127CB3BD01281D3D024A503E7C03C8BCFC203B3DF2A9A6BD8228AC3DB6AD053E1EC81FBDA2DE253E80A18BBEB0F2883CCC293DBD55AADA3D42D1FBBCB307293E7EDEC83D4C21D5BD4AEA603CF88B553DC6746EBDF1FFC8BD5F0483BD7144863DFBB932BDD4B2C23DEE7CBEBD9F352EBDE2372D3D89D2B8BB589463BE1E8E3CBE8B9B753D866C37BD7FE252BB6533C03C76CE5DBDD026813DDE5A153C64B1943C609212BB3E10533DB3839EBC4616253DBE341D3E0009533D957FA93D243A8FBDDE8797BD0A6E73BC5D62873D246B92BB6F5302BE2699893D9FA1D03DF6FE10BEAE757F3C50B782BDF61DEF3D000CC03D712C60BD54AFC1BD,'2026-12-03 06:59:01'),
(32,'Tên: Kẹo Dẻo Việt Quất & Chống Oxy Hóa. Danh mục: Kẹo Dẻo. Thương hiệu: BerryZen. Giá từ: 85000.00 VND. Nhãn dinh dưỡng: Gluten-Free, Organic, Vegan. Dị ứng: Không. Thành phần: Nước ép việt quất, pectin táo, chiết xuất cơm cháy, mật hoa dừa. Mô tả: Kẹo Dẻo Việt Quất & Chống Oxy Hóa được chế biến thủ công từ nguyên liệu tuyển chọn, phù hợp xu hướng ăn uống lành mạnh tại The Sweet Lab.. Calories: 275,0 kcal, Sugar: 22,0g, Protein: 0,5g, Carb: 66,0g, Fiber: 4,5g, Fat: 0,2g','da15b29e2259b53bb7f33b4b150838d3e0189bd0887db96714d7a1732e3d3112',0xC15537BE197F923DB0B8E3B93C40FDBC86FD17BB80E3473D9130483EBC04673D340FF23CF1C46DBD435FAE3E833ED8BD20B131BEE1CCABBD5937E8BC60A2903D3903623DDFA5DE3DB7C320BEC60737BEE86F9DBCE8A4CCBC4DF2103D525C3F3E465121BD089EF3BD10A680BC46ECDE3D8448C5BD1CEBF2BD42EF4E3D6AA19B3E0AA94A3D983E31BBA9AB953D6EF7C8BD1F32D33CDB1C92BEE845BD3D3C76373C7AB40ABC8DEAA5BDCAB4F8BB512C1ABE0AEAC43DDE42133D04D976BDAE90B53B75EAA63D04E6C1BCF2A2CCBC54BB053E500710BDCA6431BCB39583BAA41B61BD66ED70BD31A0883DE65687BDC24D683D1A858DBD8ECFB13DFF6EBEBD1D4FAC3DD000CDBA8FCB8FBDA17B1E3C8C0100BD71052EBE6037A6BAAD28EB3CFA7503BEC3281A3DF7994C3D7A4ACEBD9E95503DB6B86C3C3A10183B43C5DE3C3CFDC2BDD809623DF7BCEE3DAD74023E3807AABC3C9DD0BDA2AC0B3D33E6F7BD9F8CA53D12DE05BD0A9DF6BD48D48DBC6504D73DBB772E3CC753E83C0A62A73B161872BD9D47D13C34921EBD6B7E1FBE8CB1863D7210DB3D00079E3D9E61FE3CB68FF1BC5F4FBBBD06B7AF3C7CF0093DD515A7BD5209FB3D1E3AE23DD10ED1BDC2CE6CBDC73F71BD98E285BE13E464BD36D0003B1799CC3D58727EBD66F1D4BB318402BEF4A62BBD25CFA8BDF242EC3CCEF49ABDF0159EBD65785CBEA3D0303E55BDFC0AC251493D898D093C8A8B383EC68603BEBABA093DF94AC7BDA7BAF5BD1A22DABD76B1E13AE31689BD58FD59BEB4EE613C84ABBABDE818A13D330B473DEE8982BC3CEE0ABD7E3692BDF8CE903D9B0B763D243F16BEEC3FC1BCB4C94EBD75D0CB3DA4808BBBE1FE39BD9FB2CBBD27D7ADBD3C75983CE6F7C93CB644BB3D1DBC853CFD10C1BB8E0EAFBD02A9B0BE88DD66BB796E98BD9F8F103DC1BD4FBCC7039E3D64CF843EAF8B35BCFE164A3EA519F43DB4B9CEBA56FFA73DE657913CBC106EBDF70E353EA74C813D703217BEDEEF15BEB3D0A0BEBEB6603D86A6F03D0247BABD6266333DD2BE643D387FE53C525E99BD3260DCBC14DCE2BCDCEDDABD8AFCC6BDA5A5EDBD0A33D9BD89020ABED4C152BD3BED4D3D1E02203DA353B0BD7C47FFBDBCE1473DD00988BD780627BBB01774BA0008CE3DF7C9183C3AE5CE3D49CE0D3EF85C253E6044C1B97B524C3D62F8E9BCCCFFD5BBDD35B63DDECD47BCDC1D863BCE6B103E3C3CCC3DF08BFDBD8850B03D5CCBE13D76607EBDFB2A81BDCE89F58A7643CA3DFF7C5A3D64847FBD725C1A3EA41C983DBC9CEBBCE460CCBDF0456B3DAE8F6A3EDCA3A2BD5E0BFCBC94E2DDBDD24D3B3E0F6014BD1CCD103CB3F0233E1C477C3BF4DE4B3ED79BFCBC29ABB43CAF76ACBDA26E643DF36CA0BB604D0FBDFC62893DA26CCCBC9C18BF3DECE94CBDA5F6AA3D6AE1ADBAEC1B013CE6C9A0BEFABA85BDAA69613E8D171E3E168EE0BDD4D7EF3D148438BD684CBBBDAFD9F53D68F801BE8EFFBFBC1730FDBC5C04473B5B2851BD1FD839BD9177BDBDCA3125BE229BEDBDD2C10C3D9771913ED188F13DC94FA6BD4695A7BB1DDEF53BE3ECE23DA00FF2BB7A3CF03CBB1C26BE8876E7BD84FFDE3BAB2E273E5648E8BC2F9906BE2A372E3D87ECF33D5EB71FBDC9E5A53D1CCAA63DE854F6BD18DD7D3CE54516BE82225B3C63C285BD53B471BD07EECABD01D40DBEBED7E13D2882F93D3669773DACBCD1BD4E6FA3BD2BC181BB723B803D7032BFBDD9CD5B3D50FA60BDE7B76B3D74BE143E0406483D1B3EA43D01AA803D4AC3F03D098B373E6B1ADB3D2C7DD9B3C25BFA3D5DAE9FBEB88D1BBD7056803D9CED123EE49B61BC0961613DDEB954BDE810463D78CE343E82FA2A3C44D6DE3D4A3EB8BE971B7B3D4C1981BD007F343D2429A5BC4FFEF63D0AD7BC3D18C1FFBDE160043D5795613D916E0F3DDAEEBFBD5F3EACBD19EDDB3D64D78CBCB5E9C3BCB44DF4BDDE76BD3A7CC2313D9897153CD5D259BE06CB0CBE50ADA6BB90EA59BC4EDDAD3C16FBD4BB5D711ABD3E24883D4A565F3BF40C8DBD24F119BC9231D9BBFD03F13C80A440BDFCFF203E60CC35BD89F1683D69606ABDC1D4A3BDAF8E8D3D490A883D270B4ABC7F1335BE3E19283D69E2DD3DE7D6A8BD48A92D3DDC388ABD7AF3973DC0FE443D98A61B3DD6264C3D,'2026-12-03 06:59:01'),
(33,'Tên: Kẹo Dẻo Mâm Xôi Đỏ Không Đường. Danh mục: Kẹo Dẻo. Thương hiệu: BerryZen. Giá từ: 89000.00 VND. Nhãn dinh dưỡng: Gluten-Free, Sugar-Free, Vegan, High-Fiber, Keto. Dị ứng: Không. Thành phần: Nước ép mâm xôi, chất xơ hòa tan, erythritol, pectin táo. Mô tả: Kẹo Dẻo Mâm Xôi Đỏ Không Đường được chế biến thủ công từ nguyên liệu tuyển chọn, phù hợp xu hướng ăn uống lành mạnh tại The Sweet Lab.. Calories: 165,0 kcal, Sugar: 1,5g, Protein: 0,4g, Carb: 38,0g, Fiber: 18,0g, Fat: 0,1g','70ddb3d9d897b7a7772c36ec753de62f904825603a97c5daf182830e4d0325f4',0x7DAA95BD4F6D82BC1C22003D637B53BD24072FBD1B2D3CBCB2D8263E00DA253D201F8CBA69A746BD8810B83E39B25DBEEEBE45BE759D1EBEE2E18D3C1975A23A2452E63DC3B70F3EB0C415BE5A6B6DBDD7EB153E7BE968BDD17F9E3C82DBBD3DC88A903C268A2FBCC13E023E54FDCC3D7C1DCEBC693A57BEA6AB8B3C79E8563EA214B53DD43160BC621CBE3DBC64103DFAC97FBD3F8F78BEBE87C13CA64203BD96BED7BCAF341BBE257C80BC241E64BE7D46DD3DE8309F3D088189BC004E8A3D2F5A873DE965A2BD389557BDEDB24A3D1B819BBD29F4893CD54C4E3D524296BC82930CBE7AE60A3E9A137BBDF633253C946C2ABDAC03813DAE6984BD9038223D96B2563D3B4368BD23AF5E3DACB374BDAEB41CBE9EADC0BCA542953D8A35B0BD01DFB33DB136ED3B20ABA5BD761CA63D760916BDDBCB123AC66B533DFA04A2BDBE94723D7F09013E2935103E4FCD79BD705D00BD6BB2AD3D360BB3BD0C567B3DA1A993BDEDA4CABDAA6F073D86F8983DAD3F55BD43D9C43C690E27BD4C7246BD582A583DDA41223D58A383BD587A6E3B60476B3CA0E26B3DF482993DA8A7993CC98DAABD502B163D466F62BC7D6C70BD4AF5C73DDEF38E3D7CAFA9BDA73C92BD846E86BDAE4C22BEDB4B54BDB46D1FBD4028E33DFE1805BE66FD523D22EE22BBDEDBC2BD302606BEF5FB213D7C96D23CE45506BE39E37CBDA3294F3EBEBFFE0A44634FBDEC62FDBCF2AE5D3D1846F9BDBF38833D1A2BB5BDF72024BE90CAB2BD966921BD77C7D6BD4EB527BE220802BC0A395ABDCE55263DF06F0C3D2F28D2BC1B6A4A3DD11555BDA6D8F33DCEFB463D1AD000BE3D2184BD40A0CCBC3053233DD974A9BCD073CE3CA3AA9CBD33BE2FBE021AE0BC0A56963B420DB73DB753C7BB2F6DB43C2E4498BB4EF382BE6375683D9B5273BD9277353D1786E8BDAFBE463D8C46B73D9CE805BC44700A3E0431083DCC2B33BDF09172BB14AAA83DFB18FDBD9342303EE461E8BC3608ADBD3E95A8BD255D63BEBB6A253DCB8D163EE7A634BD8FF4F93C0478CE3CE5337DBCDE8221BBC64F28BDBFDC5B3C55330ABDB4A005BC5F75C9BDDA89C2BD66EA12BEC8F19BBBF809A73D546460BC7E77E3BDD0EFB2BDD7BD3E3E4BC9F0BCDC9F663CF9ADCEBBAB41373D4AC8793BABE1C83B3201033E231C533E92F441BD1FEE933C0231FABC803D2CBA4A7E3F3E5F6590BDDD0012BCB6240E3E72FFCC3D86226CBD8FDA243D8550453C981BB5BD812A7EBDCC44EF8A72D7FD3D3442C23D4E5806BDBE321C3E9748883D6475C2BCCA28C3BCA8880E3D20A6F03D3DA536BDEC382F3C134FA6BDF1C3593EB218023C79181B3C6BAA6C3EA0EC78BDC168E83D9BCC87BD3714B4BD8A0585BD1A0CD03DA4CB193CEC2A92BCD2F5ED3CC80CBE3B6EEA843D4746843D9102853DC05F343CF47AB43B749966BE29A952BD3DF8B43D6E49823DE89EB3BDCA70E83BCA5E833D995188BD7245F03D1E92ABBD18647B3CAEBF203DE58B90BCF0740EBD78BDFABB0EF5FD3CD19FF0BDD1BA6CBC5DD64A3C8D48483ECE71E03DA73FB7BD43F70A3C4298B8BCBF86843DB6F64DBDCD44053D451167BEE91878BDFA0B2EBC3FB6863C6A43BE3D3C96F9BD8E04FC3DA1179D3DCA2DF1BD308D813CE24BBE3CE906B8BCD469BA3D0A7A41BEC5D3F6BCC9187DBC9E74923A749D7CBD67A602BE75E7163E0C79DD3DE1BD6ABC9EFB81BD3E263ABD73BE57BD5301A53D6CFDBDBCD609073D308A16BC2742BF3C4E91B53D522487BC9643B73DC9A5EC3DF65C8F3DAAA7E13D5E69303E28D9D8B3A143FB3DD817A6BE712F34BDFE3A36BC8A25843EFAEB70BC424E133DC49E9CBC7CDA7C3DC0B55E3D556A133C25FD0D3E5AF695BE5EC59B3D023489BC4094313BF2377CBDB05A103E9C37143DA0BD18BE64B8C1BB5A68F3BC688D37BD63FAC5BDD62795BCEFC32C3DD7B8703D08CB483DDA7CD1BDBC711C3B661A373C4768A83C85DD05BE41AE8DBDAEABE53B10CAF7BB29A8BDBDB30B0D3E1005D6BDF13DE53CD274BABCAE3AF3BD9217D23D45B4D93B95DFD0BA0B998B3D42790D3E7758A9BD0A67A63D00B4D9BC7C2BFDBDAFCA283D422AAF3D98D507BD386294BD91CC303D8A03603D74E7BEBC73A7B83D05009DBD612F6B3D0EA15B3C88B58CBD5FF502BC,'2026-12-03 06:59:01'),
(34,'Tên: Kẹo Dẻo Cam Chanh Dây Vitamin C. Danh mục: Kẹo Dẻo. Thương hiệu: BerryZen. Giá từ: 75000.00 VND. Nhãn dinh dưỡng: Gluten-Free, Organic, Vegan. Dị ứng: Không. Thành phần: Nước ép cam vàng, chanh dây, pectin táo, vitamin C tự nhiên. Mô tả: Kẹo Dẻo Cam Chanh Dây Vitamin C được chế biến thủ công từ nguyên liệu tuyển chọn, phù hợp xu hướng ăn uống lành mạnh tại The Sweet Lab.. Calories: 270,0 kcal, Sugar: 23,0g, Protein: 0,4g, Carb: 65,0g, Fiber: 3,8g, Fat: 0,1g','150b97fc94cc8870954711b7b9188bfa3aecb48a8809af1017364c2c61fb802c',0x170876BE2041F63DA2C6D23BE6DC0DBDB00F503DE30EB63D01F3823E26B6563E128CAEBD2FCB1EBDD65F973E78D08EBE002575BEAD4F8FBDE21581BD285305BE33BFC6BC7170583E6ACE80BE885C22BD368922BEE76F91BD17A6213DF1CD513E70BEABBDA3A8D8BD7AC0743D4374BD3D18DB3DBDA270A6BDB868A0BD84A78D3E5FE7E63DC87F99BC51ACBF3D4C4BC6BCA455F2BB22F467BED456F5BBE217D53DB68E39BEEEFE2BBDB8A7013C9B4119BE53C3FE3D13BFE03D727C913DEF9BF43D4ABEA93DF4F0103C9C8020BEE44C073E91FC8DBDDE269C3CEA4B45BDCD72FDBB00541ABE462C3FBDA71A0F3DF809CF3C582EB2BDDF90AC3C16D460BD290A903D0080083B120E6BBC37A91D3EFA5927BD409F9FBDA6FB67BDF415CDBCDD7C02BE3190D53DB8F1B33D5896E5BDA9784C3EC06973BDA0E849BDFC40C53D49C842BE8BA4A83D4C8AED3DEEF8AC3DACF54D3D548C25BD8CD3CB3D6607E9BD6BDE1D3E8E56523DF2E2AABD4B5F8DBDC220EA3DF2A28EBD9891BEBDA85589BEFFB4C3BD5840523D1FB3ECBC4545C7BD7E7A723DD3401D3DD549203E0AD1403C4CFF28BDFB213ABE7A0C283C8AD70FBDFF6196BDDF7FC43DF20C5E3DF9FC8EBDAEC41E3E0B5D0ABE9187A8BE4584E23B432D543D79DD0B3E8A7534BEA76706BDFC33253D3F728DBDF64A09BE686CBD3D6A4AE1BD658750BE7DF631BECB58DE3E36C4F60A464198BD5A5FE23D4893523E40E1B1BD3B1AEB3D346CAA3BB95B48BE8A6B84BDBEE94BBD5AF56CBEEA5911BE22E800BE683CC5B9B5A8973CF0DB79BD54BBA23DBE7F023DD41654BECDB65B3D59FB8D3CC2B36BBCF452A8BD5913853C26EAFA3DBF4DA63D6C375EBC29E943BD46F28E3DF2589A3BD75A44BC4BA5513ED5C8C1BC94B54C3DC82D0DBE32158EBD6CF940BD80EE94BDBA51C13BA7163A3DE4D1883D94DE4F3E562E72BDBC29103DEE7F993D6092B2BC64235C3D2204833DA5AE5DBD1CCD253ED6DCA4BD527C10BEA8DD92BC32D3ABBEAE2890BD5ECB153D40FEA0BD7B9EB53C0854A7BD07C7E23CC81ABCBB1B258C3D1A545FBD0366ACBD004BE9BD163A45BE256F25BE14BC41BE8BC2733DB341043DD0A29EBD5099D1BC650D31BEA746E73DF44C3FBEEFC785BB3719F53DA3384B3DAD4BA9BDA4C2713D3E7D9C3D7283E7BB17A2AF3D2C5AE13D1CECBC3D7AD1413D6D2A003EB9CC9CBD0387DF3C28D0B03D7A7BA9BC4B2B5FBC671C773D64CB083E5DC32CBE5BFBAB3CB355F38AFA61333E7F95FA3D291B33BE8C70F33DEA0F043E1A5466BC02124CBD24847C3DDC9E5F3E72AF9CBD02B60B3DEF6FF8BD82F9003D426649BD93D9213DEA655D3ECE144B3D5CDF653E86EEB7BD6E7CAA3DBC4E05BDEF5245BCE21B723CA095393D6360063EDA23C63DBB68E73DDBF6933DC81A3A3EA929D93DA1CFE43C88E870BEE2CADBBDA1F72F3EB17A083E5347A1BCD2865B3E2BE505BE77ABD6BD4E82723ECC01C9BD148CF6BC3BBD87BD92D241BDD8ECD5BD36A16E3DC367F2BCDD808BBD7A301BBE8884F0BA9ADE993E4C57713DE3C330BED995703D3ABF0F3D54CD443EA369523D4C3B55BDE22DC4BD22391EBEEB27F8BCE36CE4BCB71CDEBDF98A0CBE509CB9BAC4495EBC30F66A3BB6A5083ECA42B83D92406CBEA46CC73DA09031BEAA0CC63DE8ADB7BD377883BE752390BDD5222C3C37410F3EF1CE253ECF87A43D5048BABD575D35BE53A8BBBDF472373E3DAFE9BD8EE8B33C2BCEE5BD7E578DBDFD069E3D4397763DD79429BD08FCC93D0CF2D73C38A6843E2E88463E79FCD8B3C1E0703E1C9EAEBE38C8FABD9AB38F3DF497513E357236BE43509EBC287447BDD289033E93C44C3E3C2B283E34FC453E5C9478BE08A31F3DDAFC5CBDC4FAD93D3A99D4BDD379363EC0C59B3D4E3788BD54B1213D92CF97BDB84FF1BD81FE09BE54C4F3BD6DF2AB3DA44496BDA4A0AF3C5DDFADBD466FEBBDAF16043EFEB59DBC29032CBD3E26EFBD5C037C3DBAB5CEBC75B9DBBD3A829E3D677FA9BD4434253E257C7A3D54DE85BDEB6EFBBC0C4AEF3DD29751BCF5B6DCBB9798863D4BE2AA3C4B37333D839CBA3CCC130DBEDA702B3DB921F93DAC8FE53CE53F18BEC91F8B3D1377D73D6425D6BDECB77ABDE2F2B9BDC06FE1BC846A7E3D456B27BE161F79BD,'2026-12-03 06:59:02'),
(35,'Tên: Kẹo Dẻo Xoài Cát & Hạt Chia. Danh mục: Kẹo Dẻo. Thương hiệu: BerryZen. Giá từ: 82000.00 VND. Nhãn dinh dưỡng: Gluten-Free, Vegan, High-Fiber. Dị ứng: Không. Thành phần: Xoài cát Hòa Lộc, hạt chia hữu cơ, pectin táo, nước cốt chanh. Mô tả: Kẹo Dẻo Xoài Cát & Hạt Chia được chế biến thủ công từ nguyên liệu tuyển chọn, phù hợp xu hướng ăn uống lành mạnh tại The Sweet Lab.. Calories: 285,0 kcal, Sugar: 24,0g, Protein: 1,2g, Carb: 66,0g, Fiber: 6,0g, Fat: 1,0g','ae66e5198d0519d0b5cc5a3de1961b75f070d36e244ba26a782f9f6c5e904339',0xA6A945BD4C0F3A3DBA20693D8A71ABBD34B7B4BC151C2EBBE7F3323EAC7E433DF6B6CDBC68C9AFBCF292C83E520873BEA25C2DBE8E455FBD5E68E8BB0B1C273CFBAE393D66BEFD3D8B9C33BED555CDBCAB79913DACA2D03A6E9D153DEB8B2E3ECF2EA6BD7EAAA1BB5E3ECE3C848C8F3BA63FDFBD371195BD4F8998BD66146F3E2036C63D10D98C3A52652E3DAD5D8C3BBAA3873C4C1085BE4B56143E953D883D58D1C7BD3C720EBE08B918BDC93184BE0813D83D68C4163DF0E835BA326070BD244BCF3DAD7723BD102366BD40F4EF3D84875FBD1F5E2BBD90A9A1BD84CE8BBD0A63FABD9775873C03B993BDD236DE3CD02624BDAD1A8A3D22BE64BD6B29123E74D1733DA4536DBDDCB2C8BC32749FBD981938BEB41D3DBCEC67C43D0D4A06BE1FE79A3D28FE6FBCAB9DC7BD29E49D3DE2A2D53DB7509BBC942ADB3D3AE3EBBD3FFA8BBCDACBC13D0BBC3C3E70BBCD3C46C4C3BDC064153E0DA8D6BD5AA65F3DA92AD7BD4DA0F3BDDF580C3D70568D3D1CA75F3DF06FAABC6A3B853C9AFB56BD2253413B4BB13BBD6264A8BDFAA6613D6027633CB0E46E3CF02F45BCB6BAA9BC9E8C38BE9EA2FC3C0E05A53CA556E6BD7D97DE3DBA40FB3DE2A6E4BDF1D601BE379BFCBDA33F53BE483AD0BD1F346B3D21C6F63D52CAE3BDCADDAF3DF0D355BD4C81F5BC8DB719BE01731E3DD68F253C1A961FBE561639BEF59D243EA5E7F00ADC6260BDA09A6FBB41F9C73DA1DE2ABE8C7F113E0691E8BD23711BBE8C1CBFBD7A3BCBBD523A94BD1CEF62BE20997B3D2244C8BD4058EABC0ADB6B3CA5A58ABDDBDD213C50037FBD2359C03D7F90D83C6C01C4BD906FA2BC0AB2D93D56ED503D17454EBC765E98BCAC2E26BEE1052FBEE553B4BCCA6DF53C1050EC3DC75017BD870BBE3CCE9657BD861CBCBECD39FFBC1B4C91BD186B1BBBF88E5ABDCA17393EDE3B4C3E874DEABBA4E50B3EBB39AB3D756347BC5A337D3DEE62C13CC3B299BDE2F1C63D78495CBC9E4173BD168AF1BD089079BE9F682E3D527A113E6C9A99BD2B82DB3C4044893C68A8853C523FBA3D60BB2EBBACF8933C2CB7093D93CCA8BDD24178BD2E2E12BE8B8406BD448997BB933B063E40A4CD3A0DB2F2BD5AF376BD6498003EDB8495BDFC8E093DF6C828BD53C8893DD604773CD336A33D01F6E13DC312463E6D643E3DE73CA23D9D1DCD3CCF5792BCFD56363EF88286BC60020EBD5646123DB031133EC56293BD203C9D3DB0F3773D5A0870BE414E1E3D7A19EA8AABD9BD3D4E722B3DC89EF0BDF3E5B03D965DA8BC651A0E3DE8C98F3C280382BDCA653F3E8C3719BC555D40BDF9DA43BD2BC5523EA83C55BD724A51BD5315733E15EA0DBD7077143E12F2C23CF06AE2BDC600B9BCF777083D0C9B11BD4C6F51BC67F9383DE19E24BDA43AAC3B58C4663DCD86EB3D5532B8BD2A14A1BC4E818ABE716DA0BC5C9C0D3EC6AEBD3D072F85BD687FC03C03951F3D6D3E95BC031F013EB23D02BE6807033BAEB548BC900553BA1B93B0BDAE7398BC580056BD500D40BE6262A9BDA53B103D3B3E843E8DEBD63CDFA2BCBD6ED366BD1453CB3BF067173E06395DBD6564813DC34070BE7CBE75BB9173943CEEBD273D9A601D3DE3F012BD8F5AB93DE1F7873DD19CB4BDEAA98DBD765D1A3D6616C0BD7288D23DC0213DBE7C8AA1BDCBC02CBD7EF97ABDD18A49BD9AC4F5BCFEC0113EC7A71F3E8292B03CBFAF9CBDF0E688BD297393BCA19CF33D3BD1773D4EBDC7BCCBDB28BC11D2043EB6DA053E03AD833DB7F9973D5038113ED121383EE398D93DBCC76D3E2C10D9B3B28ECA3D3802B4BEEA8314BEC543133D15F8733EA38C213D4E1418BC908313BE34590E3C4DEE933D8DFF383D783EAD3D83F09DBEC7A2B73D672B02BDE86AC43D79E590BC257F283EC032D93D5FD4B3BDDB2C40BCE02E143E8384E0BDACDA4DBE9E83CABD44CC1C3BF3C0E63CFFD09B3DCEAC1BBE5FB605BD90D4123D80AC13BD36CB11BEF9D449BE3330323D10D79FBCDF09B8BD80C102BB42900F3C0895A7BCCE403D3DCC659ABC2A48843D251F22BD3B40253DA8AC9A3D4CB63E3E41FE1FBD78627F3D28EA61BBBA05F8BD7C101F3EA0FDFE3D703748BD8F0C05BE7800A83DEEA6943D1D84CABD8BB5213E57E171BC8306D03D748D933D28315ABCE82319BD,'2026-12-03 06:59:02'),
(36,'Tên: Kẹo Dẻo Táo Xanh & Cần Tây Detox. Danh mục: Kẹo Dẻo. Thương hiệu: The Sweet Lab Signature. Giá từ: 88000.00 VND. Nhãn dinh dưỡng: Gluten-Free, Sugar-Free, Vegan, High-Fiber. Dị ứng: Không. Thành phần: Nước ép táo xanh, bột cần tây sấy lạnh, pectin, stevia. Mô tả: Kẹo Dẻo Táo Xanh & Cần Tây Detox được chế biến thủ công từ nguyên liệu tuyển chọn, phù hợp xu hướng ăn uống lành mạnh tại The Sweet Lab.. Calories: 175,0 kcal, Sugar: 4,0g, Protein: 0,6g, Carb: 40,0g, Fiber: 14,0g, Fat: 0,2g','ac439ee382d7020012e610fef530ab38164acc327ddd3f54471ca78d3c57cb1e',0x19C827BECEA2EEBCE96CB63DD0C22D3CB890C13D0E4D03BCFCB9733E3623E7BC47BA6BBDA4DD15BE8575D23E626AB5BDC62DF1BDA65301BE2C2B5EBC73E609BDEAD3D53C6CE7B43D0A3CD3BD551993BDA1F08D3DF48C87BDAE32D83C0FF03A3E461FB8BB9E45C03B90510E3D3A757A3DB5A73EBD6B4766BE9048D5BA4F945A3EF12A913DAFD040BDB52CA43DAC7A1D3D057CEDBC1D35DBBD6181A43D7AC95F3AB5FE9DBD12A130BE7AE1BABCD37142BE78F9103E882A63BC89DE18BE0A3048BDDC3F133E28BE4CBC2841A2BCFDD2D13CB6DD58BDD51A863DF86CD63DB64807BEF9731BBEEAAD113BAF85B7BDBD31F93DF944E6BDA5E60F3E3CC647BDD3217B3D2F570B3E5C36493DD5CC4E3D7041D4BD363A46BED2E67DBC9588F9BC4AC225BED0EBEC3D3BB438BD019C0CBE2CF4123E24337D3DEBAFB2BD6F61B2BDF62760BC423F0D3CAEFF1E3EB6913B3E740029BD21660EBE86A8C33DC67370BE501B78BC4A7693BD10DF0EBEEFD2BC3D1EAAA93D4E20593D9CF5533C1AD5F23CED7982BD6C30733D218FB2BD8C43E2BDDC604A3DDAD9933CFA6E273EB27A5DBC6CC5D6BD3E387BBDE338723DCC379D3DFED12DBEB322383EFA3B743D98A953BD0C2F0B3DCDD885BD26270CBE5B0B8FBDB7DC2FBD9F2A163D00085DBDE228BC3C9703B5BDBE4A83BD5F2A86BD98720E3C4C2397BD4B9D06BE54E609BE3371863EFC0BB80A09F4D43CBB774C3D9195EC3DACF7B1BDE577223EFED924BED4D2DBBD220407BD26A5E03B31E8AFBD3B4A33BEF1DB24BC6EA337BEB3BD56BC86F1A13DB8990FBDFFF7DD3CD3F4FABD8A1EEB3D6ED4F6BBAF108EBDD83646BD0B216BBDCC20A4BC725EFC3BECD29E3C97B82EBE7DF107BC319DFB3CFCCD1F3D9A30283D4EC7883DA647F8BC477BBDBC7E9094BE24086EBDE0A799BD70BD8E3D16229BBD2C361B3D9953CC3DAC4BAF3DFE49813D9F82953DECED40BCE260333D4785753B586D8BBC17A3723E27D9F8BCB3E149BEEA61ADBC55FF94BE0084DFBCB2D0DB3D4D81F1BD7F591E3DED65B2BC16A3533B4BF5D03DE51083BC150AFF3CE27949BDBF459EBDA23F11BE4A975EBD7B4F34BE2BAB1BBD2D38EE3DCFBC9C3C237182BEFE64403DB5DD98BB7A6D81BD4F721E3D81C769BD4B3B8F3D2399EEBC5AFE053E41BBC73DE771083E61C522BD280FA1BB2E88FA3DAB116B3DA634543EFC686BBD20D2F7BC05F6C33D6AF3723D5F2C08BEB100023E587D3E3B96441CBE6DCF8BBD63BCCB8A42CB753E9C0065BBDFA067BD121DF73DFC05DD3DA44EA83BB6AFA73CE42DFE3D33D97A3E9FBE1BBDF68063BD5DD50DBD8C5A153EB2308BBDA10565BDB2F3523E3C25C4BD063F633E4CEE3EBED1B51D3C4393BABD57B93E3EAC5346BD46F03BBC4425C43D40FF883C74D56A3DB3423F3D506A0F3E7D1D5F3DCAADD5BC828061BEE2D0F1BC8072C93D4840233DA1AFEABD796A1B3DDF82C8BCF5FC0EBE89946B3E39E047BD1DAC2F3D027FD1BDE88A6F3BDBFF0E3C6F71533DDD9D0CBE5ED050BEF7C300BC3637813D3F49983E6486603DC777ECBDE000533D06CC693BBA155A3D58DBC0BA70E7F8BCEACC30BE6A57D4BDB9DB34BD7DF3F73DBA2EE7BCFEA6FFBDF2FAC13D02B3A0BC7E0FF6BCD2E2333D7C52723D05DE22BE00D6C13CCEE97ABE85D1D3BB3A3149BD656FCABD3A2B0CBEDD7F52BE9D25F13C19AE013E8CFADC3CC497963D393B85BB219A52BDC385CD3DF0FE5CBC539E193E0A3C813C74E6113D2C48A03DA1C0EF3C3C7CD83DE6E64D3D967B443BB4B30D3E7A3D0F3E8402D9B3A48ADA3DAA9E9CBE489DF9BCD81B0E3DA6ACC43D72F4C83C86FC803D25C199BC7B5B7D3D3235913D5E8CF73DD9EE853ED3ACA2BE60C0A13D53290EBEC555E4BC6D705ABDF81E543ED7969B3D9F3BE7BDFA2F14BDF94AAF3B49AC223D38F1EFBDEFDA79BDC9A11D3D0B617C3C9198003E0ABE19BE509DFEBC4883A13C088276BD31FB98BDF3FCA5BDD827683D1294183C47675BBD8A0B83BC90878EBD6240BC3DEEC33EBDE4A1CBBD2FE37DBD40DFF4BBFA8B0BBDE4EA85BDBFCE193E303DFD3B061CAF3D572680BC8FB90FBDDE9D2CBDA3A0F43D722737BD476E683C1F3C873D0AE53C3D8B2682BC5C4E85BDB68395BD7E38903E15C8843D377ACE3DED75AEBD,'2026-12-03 06:59:02'),
(37,'Tên: Kẹo Dẻo Gừng Mật Ong Ấm Cổ. Danh mục: Kẹo Dẻo. Thương hiệu: The Sweet Lab Signature. Giá từ: 78000.00 VND. Nhãn dinh dưỡng: Gluten-Free. Dị ứng: Không. Thành phần: Chiết xuất gừng tươi, mật ong hoa nhãn, pectin táo, chanh. Mô tả: Kẹo Dẻo Gừng Mật Ong Ấm Cổ được chế biến thủ công từ nguyên liệu tuyển chọn, phù hợp xu hướng ăn uống lành mạnh tại The Sweet Lab.. Calories: 290,0 kcal, Sugar: 28,0g, Protein: 0,3g, Carb: 70,0g, Fiber: 2,5g, Fat: 0,1g','1cd4e55fd365fe212dcd089e808fbb95c819348d04810265703242e1847c948f',0x94C628BE9C49583DE001FA3C96D9D43CFEF280BB0CB29F3B1FB3633ED8E4FE3D8B873DBC7F4EA5BD0804803E3A5500BEE2E208BEF226CEBDA7AF36BD5EC6C4BDEBB0843C9A6C683D78D608BE567114BE6C7BB7BC16C900BD33A4C5BAF661123DAC1407BCDD4F93BD72741A3DC0C0FE3DC079FDB989E0E0BDE71B133C83706E3EBC2FC23C5692323C77C1CF3DE185083DB0A122BC8A464CBE2C88BE3D30338D3C5DB5483CFB6267BDE75581BC618F46BE8CD2463D9DAE6C3DCE44A2BD10CB0ABCF64E0C3D5786CBBB4E7F65BD4C1CB73D3C450BBD20E71F3ADC3D0EBC5555D6BD438573BDA354E23CC3360ABCC0C5653C5D8CC4BD5020563DDC4602BE2C75503D7367783D026CA2BB4A92283D1B6DBFBC0DCE0EBEEE16F63CC6A112BCDB558CBD3AECA13DB7940B3E01AB57BD315ACC3D72E514BDF21B32BD16FADC3D21B7AABD1F86883DEF86973D6507253E6DA111BC2F7CE9BD8E9BDF3CFE2FACBD068CB63DA14C463DA82749BEDB57203D860B983D0F1582BD8CB1E93C029E1BBE4484A6BC579049BDEC95EF3B90ABEBBD8D8F8F3D9CD91B3DCE87923DCB47773DE2D5CE3C6DB2F9BD4C99893D31EA7CBD36E446BDE1DF173E7C13073C13B7B8BD846D053BC1AA3DBD823B25BEA0221CB81C3F26BCD817473DF4341BBECECEDABC52A514BDFC06703C54030EBE0F140EBD1CE080BDB4CA0BBE907D7ABDB101B53D67B1090BFDE706BD6D22A33D7E534E3ED5081DBE89BEB93DD4A01DBED74234BE1175DDBDE4B680BBE2609ABB9FC31BBE3073023BF77E0ABEDA65923DC23DC53BD524CB3C4E04993D87A0ECBDED6D403D7D2D743D68101DBE848C1FBCF87FA5BB6CF3513D8856C83DB8B1683DDE74BEBD260186BD4B9B3DBDA8B835BB8062363E1643903BCE49433B300E6DBCB0DE85BEA78320BDCEE9FEBD90E305BA2CD566BCF282543D3D7D613ED799CB3B3CDC1E3E7A29743DEE1177BB5E30893D6F5E513B0211A5BDDE1D5C3E10EB64390957A1BD76F985BDF4DB75BEB81547BA2656B83DB96CBBBC8986993CB07FAFBC7D1A853D8AA79C3C48235D3DEE4C35BDC4C835BDEE30A4BCD238C5BDEE05EBBD23A025BE842CE2BC4691C13D6B293BBD24F615BEBED5FCBCB3C6653D0AA9F7BCB0D9CA3C4CEFC8BC63F4963D045CFD3C6180DF3CF720023D7E297C3DEDBE083D6540843C4E540BBD27BFD0BCF7E4803D043A4FBDE3848ABC7DF1D83DDC00F63DB4EA4DBD7E4C933D3C59A33B9D061EBD607EC6BDE752038B0875C33DA99DB73DBA28DEBDD4210F3E389D803D3073CE3A7489643D4EA1993C2CA4073ED436793B40EA983DB38208BD8139F93D8F7251BD21F12C3D8A82A23D92C721BDB362353ED874DFBCEFC05EBD08279CBD12067D3DDE6E883DAE6D113D7AACD6BC74976A3D3439713D66A7BEBDF49C193C683B4E3D346B5F3CBFA13EBE70AB583A983DF53DA00AEB3DA33100BEFD8D4F3EAC2128BCC95BF0BD5916B33DB4E790BD2261D13D49E8E43C969A91BCC293B8BD64D0503C3F608A3DEAE428BE47B306BE64B518BC28FA4E3EC4BFA43D50E3D0BD7AAAD9BD5BA826BD8A19F73DB226F43CC95785BDB8E242BED443B93B1C397CBC8378933DD0F1A13A0AB10FBEB099FC3DD87F7C3DA1F6D4BD04DFE93C2DA2D13D0DCF3BBD2EE1493CF1B3FDBD2CD0C9BB7EFE57BD5A672BBDEA3949BD775BD9BDADC4913DC8EB2F3D92E422BC0469A0BDEA95EEBD0E0A0ABEA1F60C3EA42A87BDDE8D04BDDA3F8CBD58E3733D2902F93D994B6EBC7D294F3D5DC6CB3D92FB1D3EA32C063E3DA6CD3D8BE1D9B32C7B803DE44A62BED6F1FEBD24F17DBD8017363E940D5EBD7A012A3D919DC6BD1A623B3B346FFE3DBEBAE43C7208CF3DC6A78DBEF3094E3CF8FEB2BDDCE3113D6D4E03BE6A5C163EA6AA903CE25AB6BD562A6B3D4D5CD23C7033C7BDF8D12A3CC0C0F6BC501A6A3D1297DE3BF1EEF53D7B785ABD42BE803DC84F213DF85458BC4396F8BD8ED843BDA8BA8E3D733A98BC3E6059BCEA75443DB48248BC62D2FD3D14F0993DDBB9E9BC971D1C3D7FDC0FBDF6942ABDC594F23C9B44DD3DCF4E36BD82B0AA3D38A01ABA0116C4BDE2D769BD0F2C1F3DA9FF1EBDDC0793BD077288BC78272C3D1BA251BD6F82EE3DBA0DFBBC0802B73DD08E233B80F580BCFA25063C,'2026-12-03 06:59:02'),
(38,'Tên: Kẹo Dẻo Keto Chanh Bạc Hà. Danh mục: Kẹo Dẻo. Thương hiệu: KetoFlora. Giá từ: 92000.00 VND. Nhãn dinh dưỡng: Gluten-Free, Sugar-Free, Vegan, High-Fiber, Keto. Dị ứng: Không. Thành phần: Nước cốt chanh tươi, tinh dầu bạc hà, erythritol, inulin. Mô tả: Kẹo Dẻo Keto Chanh Bạc Hà được chế biến thủ công từ nguyên liệu tuyển chọn, phù hợp xu hướng ăn uống lành mạnh tại The Sweet Lab.. Calories: 150,0 kcal, Sugar: 0,5g, Protein: 0,2g, Carb: 32,0g, Fiber: 22,0g, Fat: 0,1g','ac525aeb7b4a4c72b1d4aa3ee9c9779bc734f969051c0afd5d00169f9d27b99f',0xE751A1BDF6AA69BD79BE823DD60638BC4AADB1BDB746223D90473D3E8218243C710C82BDADCB5FBD851E883E38C24FBE626786BE8CE80ABE3AF6A3BC520FADBDC9AFFA3D682A2D3EBB022FBE83D209BECF1EBC3DA0FF8FBD66D1723DC16E1F3E63B03B3C3112B1BD16C7923D93C4EA3DD136A4BD13D965BEBE764D3CDE564C3E86CDF13C8D278EBDD532003EE02E073C77BBD2BDC69E62BEE15A2E3D58A26BBD102A43BD88C911BE4050B73B17D52FBE6EFDA23D6EE8073E0DBDC4BCF816CB3D2B36E63D387AFBBD5570A3BDDEACCF3C9020DABB48EE483DB3CE0F3BC1DB5BBDCB6247BEC925523DEE62FC3CFC0C793D2FFCC6BDFC56F73DFEB8A7BD4CA66D3DE2DAAD3D3D34F1BC5C803D3DB2FCFCBD201C01BE1E31303C1220B63CFC7911BEAA21D93D0797A63D981B2CBD3D1E6B3D7FC92DBC2E27193CC90A073D4328A0BC2C55C93D4E20E43D6006023E1475FFBBCE225FBD5DD9043DDCCBCDBD47F9EC3DE0DB81BCC98BB1BD28209E3DD0435E3D5C695CBD1A781DBD2C9413BE4C54C6BDC47522BCFE220D3D71C1CBBD5868CF3C7D169DBC1CB152BD2C56C23D944B653C61010CBEFA66BABBCC088C3B031404BE2E49333E5DD51D3D8CCDDBBD16B4403C47AF82BDCD323CBEDECB9DBDD8DF55BDA3B7FF3DE5A427BE0316A13D6AF9683B178A02BE4F35CBBD5E8F123E20AAD1BC665F5BBE066D2ABEE52A063E44B3F50AB80AAEBCA548A5BD8D7E3F3E54BDF4BD7B7C3A3DD6C1B4BD529272BEC58215BEF9E680BCD9F534BEEAEA14BEE28520BDB12E99BCF540513D1434763BD8CC0F3BB0DEF63B2033F2BD04DBDF3D9CD9A73CA4D81EBE0E152BBC2A3C63BD2C36833D86A027BCF0462ABD62A3BCBDF80AC4BB60E6B73BE2AE873D834CC03D5001543A8F1B603DE4F08FBD4E4074BE95E41A3DCB4D8FBD7E21683D2F7D08BEC9523E3D9D118F3DE32722BD78F0D73C99DE983D855358BD1CA4503D82BDF83C063380BDD65F413E375DE33C3F2B8ABD00260EBE09EF6ABEE8099ABCB394F93D1C57233DFD175F3DB04169BC8AEE793D6B19413D18DFB7BC9C61043D60808FBD2DEFA2BDAC470DBEDEA81ABE0A9D32BE790A8ABCD45C213D40C25ABD9D130DBE527491BDEE04E93D7401C3BC2705AFBC20315F3CD95FE23C70E66E3A7345A5BC2369173E6B06383E4EFF3DBDC026E83DDFDD15BD52EB603DC667343EC815F6BDDA4929BD87960C3EAAB48D3D0DEA8CBDABBA233D4C97A23DDCEE2EBD2AFF48BC466CF38AA447423EFC49713D2C646ABD32D0EE3D27F8A53D007EFA3B4364063D34802A3A9CDC3F3E0A2B84BD1094BDBA55920EBE6735343E36460DBDBA0CDE3CCF32E53D859366BDAAF1373E073D8ABD78E7773C9D7830BDAC82AD3DD246A6BD700E183D131E6BBC369AC33CDC086B3D735E193ECC3D373D6817493B53B1FF3C84456ABE7C0B46BDA6DB793DFF5FB13D1E058EBD7D7C4B3DB82202BC8732A4BDAAD9943D4C270ABE6D36C53D050531BC3A55D8BD94D907BDE677A23C0678883D659312BEF5CA26BD870D17BD1CDF463E222CAD3D02F8C8BD97E50C3CBCB0E8BC76F8B63DCC7276BD9885173D34DECBBD1500D9BDC35BECBB80D4343CECEEE93DE22409BE6931D63DDF93843CC62043BD2088343C6557AD3DCA6204BDDAAD533BC8F304BECED873BCFF1BBB3D9ADF93BD84ACB8BD0011C0BD99374A3E1E87B73D700EE63C1830683B51147ABC963EF3BD879A803D151BB93C1C47193D28853CBDF444AA3B57790E3E7673AA3CD383943D4B991F3E621C983DD95F8C3EA39D2F3E07B7D8B3EE474A3E28A1B1BE91100EBE12F39E3D199A593EEABD613BBAB5C63D2BCF71BD18FF1D3D6ECD7D3CBC831C3C504B7F3E550382BE4201F33D138B57BD0249603DAFD020BD353ED93D5BCBE13D60196FBD50DC1B3D98DFC1BCD44584BBFA63B7BC54EF5BBD76297C3DEFEF873D1A8F083EC3750ABE78B369BCBA97463DD355503CAE0EF0BD2144BBBD22B8C5BCCC90353DD0151DBED8DC103E4EE9EBBD2DF1333E26B1F03C9C1B6BBD8AF6F53D90DF0D3A889C58BD6124A13BA8BBDE3D34C829BC90E8853DD018CEBC5CC4E4BD86E8473D31CE803B1078913CACB46ABD81389BBC5BE8C83DA6B221BDAD4F853C927EB4BD289F123EDC7CC13C5C677ABD8100603D,'2026-12-03 06:59:03'),
(39,'Tên: Kẹo Dẻo Lựu Đỏ Collagen Thực Vật. Danh mục: Kẹo Dẻo. Thương hiệu: BerryZen. Giá từ: 95000.00 VND. Nhãn dinh dưỡng: Gluten-Free, Organic, Vegan. Dị ứng: Không. Thành phần: Nước ép lựu đỏ, chiết xuất tảo biển, vitamin C, pectin. Mô tả: Kẹo Dẻo Lựu Đỏ Collagen Thực Vật được chế biến thủ công từ nguyên liệu tuyển chọn, phù hợp xu hướng ăn uống lành mạnh tại The Sweet Lab.. Calories: 265,0 kcal, Sugar: 21,0g, Protein: 1,0g, Carb: 63,0g, Fiber: 4,0g, Fat: 0,2g','03f1a28fc346092360c426f91ae805d5e2a48c59cff25cab009c8b3ace1747ce',0x2CE340BE609BE23C002AEF3C0274B5BDD1F2BF3CDDF9223C19978F3D63F56A3E90BF7ABC4A205CBD886B9B3E8E9A08BE123557BE33B1BABD6C16EABDD1D01DBEB580683D97874E3EDBCB5ABE6BD508BEB87F6DBC161E9CBCCCE212BD9050FB3CFC55073DA9F2D3BDEDEEE2BCC64D513DB7810FBD065817BE8242833D48AC5F3EDE8CB3BC2B6DFA3C78FF2C3EA73C34BDDE565BBD87E557BEC433F93C76F6273C7C69D0BDF0EF1ABECA03B1BD354043BEEB1C273EC2798A3D36A164BCB7A3B13D64B7693D02764D3DE316AABD2C75BD3D5CCF1BBCAAEE9A3D1D508CBDC513ED3C1C0109BEEB04493D345EA6BDDA55B4BB2C6988BD98E6A83D40B015BEEE5C88BC4D66173D7634A6BCBBAC003EF724E8BB780C21BE38271EBDE501D73D155D02BDB170293D9ED95B3DD152CE3C2A02BB3D612294BD3A46DEBC2DD2D23DA425BFBD8840283E7CD3243E3B03B93DF0B3D0BCB5A626BC5F1F303DEA06A2BDFE7F073DAB051FBD676DDABD4E00613D4F9C7E3D066695BD7CB8563C3E1AC7BD1011FC3C9C7D21BA6A6DD13C1191E1BC9708593D9D4A30BDACBA1FBD883B2F3ED9ED28BD469E49BEA58B983DCC2FCDBA39814E3B7446163E8E852D3DDC2997BC6044C0B806791FBEE73C81BE419397BD48CE5D3D6ACCE43D2ABE1EBE06E5B5BCBEA4D5BD3AE0DBBC5586DDBD164AC23DFBD04BBD991A1BBE6E9B69BE634F843EF2180C0BE56CEC3BB85708BC250DB83D030D12BEF313953C4EF982BD144F48BEAD1F3BBD575DC9BD8A641CBE2B3041BE1FEB00BD257726BD7A21D9BB18768739A4C69BBBF1D7D13D0F0D0FBEA577143EF1AC443C195C693C97729CBD186D81BB2958EF3D9069013D5CCA0FBD52DEB7BD5596AABDE80737BD0236133DACFED63DD151323CF7188E3D43989BBDC91B29BEA038033DA8909BBD99FA983DE22F43BD66B0AF3D0043653EF2121D3D53CD4A3E13F6A03D12A30D3D4D5F533D5A26913DE5E591BDE04D1F3E742C10BDA5BBD0BD90ABB2BD7E7798BE2C50A9BC6C0CEA3D050E03BD46EB843D67A84B3D6A8905BD32FCB43A54708D3DCDB8F93C4E5BA9BDACE0713A938205BEC4D922BE965758BEE8BD6D3DF096E03D620289BC8B124EBE3E2BB4BD644FC03DE8E4DDBDDC57333D087D383B4D52C13D7CC50E3D0064BEBC8ADA1F3D183D113EE6C05C3B940293BDC0782E3DE726BABC7808153EF02983BDCAD2423C46065A3E60C38D3C5E9305BC52DD663D3199823D1CCE7BBD6698293C90DF028B3E0C1E3E53B6713DAC544CBC1D80693E9436AC3DDCCC36BCF0ADAFBB861B983DBB8C263EE6C2363D48CE363D702827BEE07710BA5EAF8EBD003ABF3C9C5B7B3E0DC8A6BC9CAA973D31479DBD4575DB3C34E99CBDBDB9763DB3C1AB3DA2AD2DBD06F0733CA39F42BDCEC54C3CF4ECB13B66A1483D547D0D3E693FD4BC0CA33EBEA45028BCB0FC2D3EF105A43DA0ACBDBD1226173EC51E09BDCAD7B7BD31D3173E1BBD5CBDD5A30CBDDC4838BD0E27C33C601041BC9A6E73BDE6C3E4BC542706BE3CDDD4BD923B00BDC0C5B43E0669AC3DB76B14BD41BC36BD6A44723D2629863D8366CC3D8A7A003CD48056BE8992B1BD50A4143D7E68C73C439EF13BE9FE03BE3A903C3E0005783DDA9236BE6AC9C03D8C9D363D59B52CBDFD668D3D49C241BE11F9ED3DDA7175BD74DA25BD5A91A8BDC848ACBD7FD6213E53D8C13D2CE0743D33243CBEC5F81CBEADA58EBD00724DBC212156BDAAEEF23CF1ED9ABC1698903D3E67DB3DF4FBD33C3CF504BC7AD37C3DCED8453EE7A5143E9D9F0C3EE7FBD9B36F956F3D4CF4A6BE54B344BE4C003EBC44EA5C3EDCDCD6BD5634AC3D962A16BC684F923D3A17193EAF209ABD0CE7493ECD5899BE4C19FB3C1604243CE311173E8BF123BDA6D7053E01F5103CA9DAF8BDC62A963D480A6DBB78A699BDBC2D7EBD1AC0B7BD2F13503D3FF900BD17CE16BC540928BE25B40BBD4D27AB3D888CE4BC4C7A26BE98F148BEFDE0BA3C3E950B3DD7DD02BCD4B96F3C63B5BABDE645C13DB87D913D86E51DBC3614553DDC353B3D72D40A3D5B215DBD315D513E6629013D488D993DDF6714BCA25622BE155DB4BD0CA8C53CACFF5DBD3B5F2EBE1C651EBBAB240C3E471495BD5680913D0A4407BE4B9FDE3DC3D48BBBE61E913CF881253D,'2026-12-03 06:59:03'),
(40,'Tên: Kẹo Dẻo Nho Đen & Vitamin B. Danh mục: Kẹo Dẻo. Thương hiệu: BerryZen. Giá từ: 71000.00 VND. Nhãn dinh dưỡng: Gluten-Free, Organic, Vegan. Dị ứng: Không. Thành phần: Nước ép nho đen hữu cơ, phức hợp vitamin B, pectin táo. Mô tả: Kẹo Dẻo Nho Đen & Vitamin B được chế biến thủ công từ nguyên liệu tuyển chọn, phù hợp xu hướng ăn uống lành mạnh tại The Sweet Lab.. Calories: 278,0 kcal, Sugar: 23,0g, Protein: 0,5g, Carb: 67,0g, Fiber: 3,5g, Fat: 0,2g','aa3b5ac88b928a81946f4380a7c135585aa9b00cb5d1d1c65503cef963e0508b',0xEC2F42BEA4A8653D2A9A0CBDA733BDBD60DFAF39F4BB9A3DED67173EFA77F13D32E00BBCB91F95BDD28CA33E2AB672BE4C7045BE0436E5BD24E882BD7C86343B3B27423C5E5F443EE2DA6CBE2241C6BDA8D6C5BD4E3CFB3B3949C13CCEFEF83DB86650BC059BF8BDF624893DC81AB63D803F1A3B12E417BEC8201D3D8935843E9592CE3DB8D40EBD3B45E23D5E12CFBCC6B226BDD84338BE10EDD03A408B6CBC99C1D7BDE86FECBDA6827CBDE6BB6ABEFBC5233E80E1C03D163020BDD9FF6F3D61ABB23DF05BA83B469B18BE29FEA43D1313D3BDFEBD993DD834DA3C8BD6D23B737107BE2EBF433D0AAA26BD6E1A073D344DEFBCB820ABBCFAE49EBDEE72DFBCF157EF3C6A03D13C78C3123E54F691BD74B0CEBD313E70BDF27BDC3D15190FBE18155A3D5FE2CBBC2E758BBD0C6B123EF92BBBBD0E896F3C747C053DD4D402BEDB2F883DCEAF073E1EB4C43D29FEF1BCE66FDEBCC643B03D86AD21BED876533D066892BC83FFADBD7A002ABCDEEBA33D319C3D3D00CE173CF0F0ECBDD951A3BD8DC1373D884B023CBE4833BDFA30033DD3944DBCFC73C73D3FFC123CC33DC7BBCA704DBE1E2CE13C9DD6A63D9B6F1CBDCEBF153E1C61B53D3FF5B0BCEC24203DA89DFFBD8CBB8BBECEE126BD6AAB21BDBE13DC3DE8830CBED4CC8C3C4092C23C183403BD695E47BD93F1633DBE7AE4BD587B19BE9E0E1BBECA4A933E4E9A020B042399BBAEB5883D6B94CD3D8642E0BC746E583D8B4CC1BBAC5B46BE1AB1A1BDD5130EBD74C75ABE7A6648BE7C4713BD9DC72BBDF8AE0F3B466066BD04DB75BB71A2DE3D9A1B19BEE2E0BA3D3907483D589DE8BCB87DABBD03018ABD765DCA3D3FA59E3DD7C2EDBC54E313BD78D660BC58B7D0BCC0A92D3B2E991F3E680655BDE0E606BD0D2626BE8B364FBE2A4F0CBDB5509DBDA8ED003EE5841DBD0EA6E43DAA77693EC9C32DBD76FA8E3DB28C1E3EA2B5293C1499823D84DEDE3DE95553BD4BE22B3E54D464BD2B2A24BEDC0795BDD51DA8BE6A19DC3B094EE73D06350DBE684A9D3DA7A12ABD917084BDB4B6CD3C3DC1C03D9CBBD63C1689AFBD1AB5D8BC7C4504BE913F20BEE78929BE739E9E3C5A92793DBA1FCFBD32D3C8BD04590BBEBE99503E61C9AABDD56BFCBCB831C5BC4070D93C228C83BD42C43E3D0EE4A43D9B95FC3D52DCCD3CAC32A53BA721A43D4ED76CBD6795053EE8BEA8BD7D826CBD4AEF223E5A3D25BDB619D8BC5575FE3C4BD0C33D349B1FBEC20CF6BB3308FC8AA33E0C3E1D76C63D788F49BD2068ED3D0C79D53D2654CF3B1358873DEEA82BBCD33A2B3E528382BC801D3EBB81CC0EBEC0DD0C3E114D55BC34CA7A3CA3D9753E1EB969BC9E43343E2211D7BCA8E3CFB9713EE0BDEACC273DC18D3E3DB65A82BBFE95213D6E7FA93D768ABF3DE4FA5A3D8823F23D77A8143E6E5E20BC1CF382BEA6D110BE868E1C3EFE9EDF3DFBA291BD3A3AFC3DC6BCB0BDE94312BE9623B53D5E54A4BDAB8B40BDE2536A3CBC63B7BCC5514EBD7844F4BCB36C3B3DF144C0BD0A9AFCBD67AD58BD1081B13E7F671A3E165903BE5F37C5BC8A88A93CC62AB13DF885F63A2A63BCBCB7B2D0BD30AA10BEEC50B5BC34D039BCECEEF33B3C7401BD9061643D555BB13D1AEBADBC49F8D33D3A8B003EFCC407BE5E56843C177338BE0DDC283E1D3F95BDC4F0F4BD1E1D2DBD2EA8CABD2B16A83D2AF5113E92D5D93A5A4FF5BDF32D26BEC56A9DBD1FBD9D3DBC9BEEBD9A760F3C1F35ACBC284807BC1BEADE3D06D5783DC0AD4F3CF290B03DFAD89E3D3EBC2E3E86983B3E9AC0D9B33CB06D3E6A92B0BE092C9ABD80B7F0B888928F3E11667DBD9A1261BDA62834BD2AD7033E6690433E7CCA10BD819C1F3E526093BE66E5893DCA8097BC1F4EF93DAC62ACBDACF62C3EF0B77F3D263D0BBE9534A63B6047043DD190AABD585427BE830D86BD9E879B3D860F62BD6094083DF69396BD89472DBDB216F23DC5E3A4BCC9CBC4BD0447F0BD6852923D31977CBD05DEB13C7AA6D63DF862E1BDC8BD063E00F3DABB172E7ABD26C82EBC01EFCF3DDE3D19BC84B416BDF7ABD23DE4A0BC3CA1A6513D190D013DA03BEFBD23D420BD11710B3E007F963B123251BE4FCB973D8FDA4D3D5C8CAEBD3E8D2B3DB12489BD885B283D98968F3DE7CACFBD349306BD,'2026-12-03 06:59:03'),
(41,'Tên: Kẹo Dẻo Dứa Thơm & Nghệ Curcumin. Danh mục: Kẹo Dẻo. Thương hiệu: The Sweet Lab Signature. Giá từ: 76000.00 VND. Nhãn dinh dưỡng: Gluten-Free, Vegan. Dị ứng: Không. Thành phần: Nước ép dứa, tinh bột nghệ nano, tiêu đen, pectin táo. Mô tả: Kẹo Dẻo Dứa Thơm & Nghệ Curcumin được chế biến thủ công từ nguyên liệu tuyển chọn, phù hợp xu hướng ăn uống lành mạnh tại The Sweet Lab.. Calories: 260,0 kcal, Sugar: 20,0g, Protein: 0,4g, Carb: 62,0g, Fiber: 4,2g, Fat: 0,3g','bcac2c7da4c6912b6cc3a1e18f3ef631cdbd7cd5fdbf0d750c6c0088c7e25506',0xED991DBE02E5893D7ACEA1BC595480BC3A184EBC3594303DEE9DB53DF1ED7D3D4469A43CE1A293BDFC2D7F3E300361BE220309BEC1DAF7BDD031E3BCC3151BBD8381073D89601A3EE945CEBD2832E8BDD2C684BD17D399BD90DA883D4D7DDF3DD72B68BD32E451BDCC1DAC3C3208803D966466BD922930BE12B5213C746F5A3E44315E3D3A270FBC608A0C3E966B633D6618BFBD145221BE1E34043DFFFA383DD0C21CBD0D471DBE47671CBDAC5B04BEAEF893BAE434A33AD17515BDC3DA633DED7B1D3C956309BD2B2A27BD16E32F3D291285BCC0A831BB8D4CC23C29FBDDBD76FFB9BDB628BD3D09254DBD6FCFE53C261EC03DD93A2BBDFE2D3FBE980A4F3D3403723C56B4AABCFCD8A53A40DC90BB79E6B0BD32C89F3C8265DA3D31FE11BD6B26AC3D5F1429BC7CB0CCBB77E52F3E9ADE55BD265926BDA6A7833CD77108BEFD64683DC4140B3E2EF3CB3D4E3FA8BDAE3B6EBD7F61FA3D7BCC6EBD1A3D013DFD1BE0BD87D104BE67369C3D20BF733DFCF825BD852D43BD1DC1CCBD2F185DBC5D5CBC3B15591BBDC4F838BB22A5243DF03EB03C02FDA83D69E0EE3B477C933C325D19BEAEDD663C2BA5ADBCF6D0D7BDBBD9BA3DD6249E3D6671B4BD4F37483D4744B3BD3EE320BE3F2A08BD52A6903CE695833DD245C9BDCB9BA83DA67DBE3CF82CE6BC71DA02BE51D94FBD1005FC3AE4D924BE436366BD35BA5D3EFC33000B184AF73BBA81AB3DCE72893D0C52E9BDC8C80B3E39A117BE94C94CBEB69CEEBDC6C3EABDD2C0DCBDA13DF8BDDDEB2B3D8D26B3BDCCC7333D90CF7ABDA14BAEBCA009A23D8B1F5DBD0104B33D130EDBBC816CF9BDC9233F3D6A635BBD4A291E3EAC712C3CD054D83CC518F3BD3CB71FBB1A1F9ABC73CF23BCB87BAE3DA0E90D3DD014613C846949BD164D46BEC109493D0A19E2BD55AB0D3D2233183C3FB4113DEAF86F3E2214383DF92FE83D119BD03DEADFC9BC1EBDFA3BEE672ABD8B5471BD03C4853E1E870CBC8681D3BD10062A3A77B883BEE70828BB86C7FF3D987BDCBDA52B013E96A614BD09477C3CCA2A0EBC7266D13C8169883D42FA5ABD2AF205BE3C8868BDEA3E9CBD8E72D7BD9CC0393D512F023E8A2D06BDA0FA30BE3A76CBBB0401783DE06A39BD14026C3D577EF43CC66B5C3DFC1320BD6C20BC3D3E97F43D5C70AE3D9C90C13DACD50D3D30E7CFBB74A72BBD1B8CBC3CE4EDCDBDA2EDEFBCA224D83D4D37873D0C1BB3BDD4B18F3DB64C13BDD65084BD0F1DC5BDB674FE8AA0C2DD3D86E5503D8A1A753DCC50123E5E76CA3D5EAECC3C1276D6BD3AFD2B3D5386523E0584293D6AC1D43DC85603BE8343053EDA33DABC96F85B3BFA2EDB3DB8DA80BD94B7483EB224CFBCBDAE32BD96E82EBED22A7C3D2F0AD6BAC2EB80BC831086BDA41430BC4260FF3D0030D539BCFF323DA845F93C4769C33DA2399DBE7CFCF4BD4AAB303E2356ED3D90EADCBDA8A0AC3DC83B263DC278D6BDFCEC963DF974F5BC30BB8A3CDC0305BD807FB8BAC47A26BDB4699BBDBA2756BCB5080DBDEEBAF4BDC0462ABA0297A13E3E3BCE3D804076BDA4F193BD740B8C3AE487F13D531C403DF012003A08DF67BD70B33CBCCB86B93BBB7A8A3D8239F0BC946F36BD85AF0D3D2429083D9807C8BDB3C5EF3D8001AD3D0760A8BDCF44D93CA86884BDAF1EA6BB62B05EBD6BFE97BDB12A72BD0546FEBD6F50BB3DE2E1C63DD6D3313D6472B5BD8A7481BDEAFFF5BC1A0BA03D861E403DD916D23D8D8D593DB26D893CD208B03DB63A6B3D744B863D519AC53DA840AC3D1740113E2E220B3E6466D9B3626E093E276A8ABECE1CB3BDAB8B7FBDCE97523E621604BDEFE7913D5B0717BEA94547BD1477503E5083003D88B9F33DC7809FBE8429A93CD917A1BD3C083B3D8AF766BC7CB2D13DAC7F7A3D1D082DBD626922BC1C4EB63D85E35F3CFC6145BE955989BD1F0D2F3DE6FC3A3DA1B0513DE3CA03BE9A4026BDE5F9C03D0EF4CEBB66A0E6BD6F1BA3BD705A6F3D3A50E6BC8C11F9BC9BB32E3BA606F4BD74F8B13DF83AB53CB06EB8BB523A683C2A890D3B4FA49ABD6940A1BDED05EB3D3AAE943CDB6D2B3D6E145A3DC2CC33BE4678E4BC1DD1EF3C1C3D89BD60C903BE278327BD245C523C9D27E8BCA63549BCF72084BD0C74B93D48A083BDA669F93CC05205BB,'2026-12-03 06:59:03'),
(42,'Tên: Kẹo Dẻo Trái Cây Nhiệt Đới Mix. Danh mục: Kẹo Dẻo. Thương hiệu: BerryZen. Giá từ: 68000.00 VND. Nhãn dinh dưỡng: Gluten-Free, Organic, Vegan. Dị ứng: Không. Thành phần: Ổi hồng, xoài, chanh dây, thanh long đỏ, pectin táo. Mô tả: Kẹo Dẻo Trái Cây Nhiệt Đới Mix được chế biến thủ công từ nguyên liệu tuyển chọn, phù hợp xu hướng ăn uống lành mạnh tại The Sweet Lab.. Calories: 275,0 kcal, Sugar: 22,0g, Protein: 0,5g, Carb: 66,0g, Fiber: 4,5g, Fat: 0,2g','5b01e119cc83696a8796772535eab0bc43c0637c7b7dae2f583aa6f4212dfc2e',0x03EDD8BD7977BEBC9AF1FE3CFE8F7BBD380E7E3B076603BCCE121D3E14162D3DA827B4BB4586D2BDD191A33E4EF365BE586234BE02FAAABDFC533C3C6C2D7ABDBBB3DD3C6500143E687C54BE2D7AD9BD4CFD853BA51D4CBCCCA202BD02D3793D8DACB6BC41697ABDB85BBA3D76F9913D524F883C8B4D1FBE84F412BC7CCB913E93171B3DAEBC2CBDABD6883D22D3BDBC32C28FBD720625BE9718033EB035203BFD889ABD3618CABD237FBABB316947BEB85CBD3C154A4C3D983C01BD75EA5B3D9F324F3DBC4772BDB8954BBD04DFB33D415EEFBC18F3173D12D4E5BCB91940BCBDF5C5BD4C6F0B3EAC8877BDFE1AB53C397038BC9FAF353DD0E5A0BD44749ABC33A38C3D7E9A26BD0D35013D2CC822BBA076A4BD56C0ADBDB08D5EBB97D7D4BCF16F813D6D602E3D4AB51BBD0B6B023EC37A8DBC1DC491BCEF70533D5E6EB0BDFDBB213DA45BE43D90830D3E5AD59DBDC2630E3C5B13A23D4BC502BE71BBA73D07425DBDFE5202BEC0D4C1BAF255B63DB0F15BBCAADCDCBCD4EFB9BC5411CBBACCEF543A300BDABBBA6550BD6858EF3CA38246BD87C92D3DEF03393D2AEB5EBC9618F8BD134D603D589B8DBCC769ACBD3C9B6A3DA0FE363DDE0769BD6D8E54BCC085213AEA265FBEBCE5BCBCDBAF9B3CD2B9E83D86048FBDF222E33C219001BD472C6EBD50FF95BDD5378F3C60D1F23CC7D657BD9D640BBDB23D973EC57F0B0B0BA626BDB7519CBC1F9FC63DF0DDDDBD46FDF23D9AB68FBD313D4BBEB992B0BDFEED95BCDF47FFBD9BD70EBEBAF76ABD65D3E9BD6270053DA805173BD2EDD1BB40FA203C58D09ABD297B573D9E70A23C87DAD7BDC6BE53BD44594ABCF435AC3D3F8DE33C1DE5F3BCCE373DBD366967BD8090A1BCBEC76CBC62ABBD3DEB3F0BBDBE565ABDCDE8F3BC6C5B48BE40980B3C56427EBD4898983D7D669ABD7834EE3DB6D8553EF0F4113A8BC0D93D8B121D3D4D3562BD060B2B3DE64D8D3D220588BD9B5A503EB3C3E43C3AD5E2BDAE02ABBD706996BE129210BBF505C43D7B76C3BD5392B83D66C4BBBBEE41BB3C2008DE3C57D2373D9BFAB5BC401F44BD600CFBBC3155A7BD78C3B3BDDA04E5BD324A333CDF25C13D082F72BD228DFBBD58C4B0BD752F083E0375E7BC087EBA3B41C628BD82C5CB3B44BC63BCC45DD43D687F943DD1AEF93D3800C5B923DA2D3C3A6D14BD7450A6BDA783043EA0F6FBBD129DDB3CF88D183E8055473DF63FB4BDED68493D2C495E3D30C78BBD04619E3C8EC8068BC602F23D76D8A63D81F678BD1854233EBE5E993D9E5CD3BC688967BB3479143D50913F3E2FA122BC5D886E3D3ABFB8BDC822FE3D7E08C43BCEA861BBBBB9693EC0F8CDBB1EAE373EEFBC553BF22EE9BCDFC54DBD148515BD3E9FEC3C251EC7BBAC9DB43CDDD6E9BBACB3983DD19E833D201FB83DF44CCD3D00F5E43CF00881BEC66593BD9C6AE13D8971AE3D6224DCBD0156673D0DEB0A3C228F42BDEC82DB3DB321BFBD65D056BDDE9D8FBC82CF023DDCE4B1BDEEBBD9BC48FF983BF555E7BD6C5398BD7068ECBC2D67943EF88CFC3D6718B2BD40FD90BD57A717BCCBA0F63DE0EFEBBA01CE3C3CBE255FBE9FFFC8BD107181BD90BFED3CDEFAABBCD576FFBD01E7CF3DBC03513DCA6C30BE704D873A1BA3F73DA39F54BD55BA8E3C03B55EBE7935353DB6EF42BD92EA35BDCD17ADBD167966BDB95EC03DDCE91B3EE83D8D3A6E2119BEDF92B8BD9222AABD2B614A3DA67C92BD7E94813D70E198BD498B203DADA1023EC4C2AE3DF2EF8A3D4310B73D8CC7F23D39CEF83DE44C243EFA39DAB3A3623A3EB7C9A2BE8FFEF0BDD0712E3D9277343E9A0167BC49D63E3D15809EBD230D883D3AEE1A3E14E9A2BC1B0F173E545990BEB72FB13D8FE2BFBB2E3DF23CE91617BEF3098C3DC2ADA93B18F6E8BD9E55D53CF8EFB3BC8C0792BD439C00BE8077B6BB42FEBD3D7F8119BC026C053DEEB3C4BD6B2C7E3BA081D73D7BB56A3C8A8165BEA012E4BD3AFC333D70849B3C0F3753BD2B77A93DE46AC8BD4243383DFC8CD33C548C00BCE0B0423DD6B96D3B3951833DFB48DCBBD8D0DD3D6CF158BD8015A23D2220A23C4A2AB8BD4CD2853BD6DBDC3DCEBA843CB22ED7BD8344303D3EEABC3C251957BD526F793DBEAC50BD702407BC666B803D8E639CBCBA6348BD,'2026-12-03 06:59:03'),
(43,'Tên: Kẹo Dẻo Đào & Trà Ô Long. Danh mục: Kẹo Dẻo. Thương hiệu: The Sweet Lab Signature. Giá từ: 47000.00 VND. Nhãn dinh dưỡng: Gluten-Free, Vegan. Dị ứng: Không. Thành phần: Trà Ô Long Bảo Lộc, nước ép đào, pectin táo, mật hoa dừa. Mô tả: Kẹo Dẻo Đào & Trà Ô Long được chế biến thủ công từ nguyên liệu tuyển chọn, phù hợp xu hướng ăn uống lành mạnh tại The Sweet Lab.. Calories: 268,0 kcal, Sugar: 21,0g, Protein: 0,4g, Carb: 64,0g, Fiber: 3,8g, Fat: 0,1g','fe6d1e75ead99a4979e16bf76a98073066051915a564ec93a8196f69a59d7153',0x1DB42ABECC108F3C4CD40F3DE4E425BDBAC4ADBC6EF904BDBCC96C3D8479DB3D443F4DBB1ADB72BDBE50AF3EB4A152BEB7E777BEBDA501BE31857BBC52333FBC370CD03CFE30BB3D160608BE79FBECBD08BE51BBCD8F33BD793328BDC05FB43D591B4BBD2CEA94BD3233B63D1B45D83D8F9A25BDE68D37BEE0A0F2B9B0B1703E5791F13DC42EA0BC4B7AE63D9B5E6A3C688C0FBD647157BE13E7083E8C5F373C5BDEE5BCBABF19BE9E9A00BD61661FBE7642933DF496313D3DA835BB12DF453D1410443D446006BDB75B1FBD80B2483D1DC1F0BDB23DA23D6750B2BCF86E94BDD33E06BE02917F3DE98E3CBD3969923DB407E1BCC9D5923DF009FABDF891663C39A08F3D72E722BD386D713D55792DBDAC55B8BD43B0DF3BE3D5473D6DB4C0BD7472E83C7EED553D5E6BC7BC9C20E63D11AE12BD2B1C1EBC481C763D64C21FBEB3592B3DEC599F3D25B80F3EDEDE9BBD1E228DBD01FEA53DA9C08EBD617C793C052484BC791811BEAD798A3D6430853B611F44BD047BF3BCFE54C6BDB92D0EBD33C60A3DFE3C143D84F87FBD8999183D3CD5B53B42DEB83DF812D63B97E5BCBCF955F6BDE498BA3D3B000A3DDCA858BD58941C3E78D42E3D1BFDBEBD76113A3CF8D329BD778347BE9E352FBD3C61C2BC96611D3C5A1BDEBD90639C3C4041E2BB23C009BDA2060CBEC1CCFFBC7DC309BD7BB116BEF58C5ABD4CFF5C3E1D47030BAC08173C5A1D563D9F9BFE3D5F26EFBDEF63AC3DED13A1BD77332DBE6BA2C6BD480D04BEDDBC8ABD9C98F8BDFAA0153C3527C0BDC4DDC23BE589B33C31384D3D8870373D3A8858BD723E163D2101493D1E34DCBD1D8EA1BD3E481CBCAFBC7B3D7DE1E23D90552C3DB3C0D9BDBF7027BD1CEC30BDD4F1EA3CECACD33DA17BED3C66EAA2BCB7C269BD50C77ABE9C8D5BBD72F500BDF342273DD97536BDBDC1943DD4556E3E9402C63CE44D063E7D9AFD3DF22486BD22DB003D4CC6233D6DDEBBBDBD8D6C3E5770563C7F3706BE228C0EBE541C95BE5F96293D0398EF3D3FE9FCBDF605B43DB10CCCBB1318C23C86211D3D657D2E3D989FD23C404394BD3D01543CCF5AE1BD15AC07BE3F993DBE0415C9BA74B60B3E4B7793BD7CB31BBEE7A998BDC5FD8F3D37273FBDF60D07BCE8E1ADBDED98843D8CCC66BD9E5E5C3D7BC68B3DD042033E945D993C8A84A13B54EA0CBCE40E213CE362E93DE1B4EEBD4BF08CBD09E1B83DE592903DF448C5BDBF60933DD6D8083D75AAE6BDB23A27BDF5FDFA8AA5AC2F3E4A51323DF8AC8EBD1BA7D93DFA6DCB3D846A20BCA505A83BA1A7F43D88A43F3E1AA9A2BC99F09D3DD64AE0BD4678E13D35E293BC4361973DDEF3133E24485EBD6099F63D2311F6BCBCE3ADBD1A3FA9BC72F1423C3815133CA4DE32BCF27399BC5D54063DAC3A5D3D579025BCB1234C3DFB76933DEE11F9BC801473BE5397A6BDF59B2A3E223B8C3D0F4222BE67BB193EA6DBB03C67C368BD1893193EB9D93FBDB1FE8F3C904D063B4AED393CE058A0BD58B537BDB0DE5A3DBEF4A1BD3A7571BDB048B5BC19B5AB3EF43F3E3DD3B0E6BD201E58BD77F472BCE90DEA3DF78404BD5421383CD45631BE053287BDEC5E0FBD7CA1513DC5A5663DE7B8CDBD6639F83D20F2CE3DDCE301BD7E769D3D7CDFC93D3D2AE0BD1673243A481A3ABE488360BDFDAEFFBCC10415BD4FE1A1BD56E030BED07DA13DE909073EA4FA9F3C485EF1BDB624F3BD711C9ABDA908BE3D9A3F86BB8A76AF3C81AED4BCAE0C743D4B87F43DD24C6F3D5152DB3DF8B0DC3D4689343E417E073EE96CEB3D4D61D9B329651D3EB03D9DBEECB894BD1283CEBB8029693EDE0AD83C4F416F3D95EE51BD1365593D4350253E360CA83C2A81273E7C6695BE994D813D2F2834BD2B4F0F3D7F3990BD0A77043E6E6DB93C7200CCBD5CC58C3CB9B9323D2B916ABDED9114BE8A1D9DBD30876E3D81B7F13BDE32063E5E0729BE9A4FABBCD13DB13D9526983CBC4DFABD9915C5BD393EC03DE91B8FBDDA20B7BC6683673C7B49CDBDB4F30D3ED79D5A3D0DC9FA3CEC9992BCF27E4B3CD064013D04680C3CBFAE153E406F01BDC8B94E3D3719CB3CCE501CBE6CC071BDE44C6F3DFFE0CABC83171EBE205B9E3CBD44233D92312EBD4CB6933D723983BD451D213EF027073D84519BBC4E8C133C,'2026-12-03 06:59:03'),
(44,'Tên: Kẹo Dẻo Atiso Đỏ & Hoa Cúc. Danh mục: Kẹo Dẻo. Thương hiệu: BerryZen. Giá từ: 48000.00 VND. Nhãn dinh dưỡng: Gluten-Free, Sugar-Free, Vegan. Dị ứng: Không. Thành phần: Chiết xuất atiso đỏ (Hibiscus), hoa cúc, pectin, la hán quả. Mô tả: Kẹo Dẻo Atiso Đỏ & Hoa Cúc được chế biến thủ công từ nguyên liệu tuyển chọn, phù hợp xu hướng ăn uống lành mạnh tại The Sweet Lab.. Calories: 180,0 kcal, Sugar: 3,0g, Protein: 0,4g, Carb: 42,0g, Fiber: 12,0g, Fat: 0,1g','ddad0e78c6216cf0db1df51fc2eb6ddc995da5d6861f07f1c137d00775a8da2a',0x0EC932BE9C0DFD3CF73F24BD0DEF1ABDE34CDFBBDA29DC3C64ADA43D780FC53D4E0CB8BC432515BDA660AD3E921B67BE55D780BED0D319BE0E0136BC0E1C9ABC8614D53D19A21F3EE8ADCEBD46D8AFBD61CA443D70B59EBD47DB68BC0F4BFB3D3F1B303D9063A8BD11F28A3D631CD73DE9E802BE8DBC45BED4B8103DAECA303E4E7DC43DB6B5A1BBC4B8CC3DFA64DB3C943928BDFCD567BED5F43B3C82DAE8BCEA0D43BD49DDB8BD537C87BDE47A29BEF278CA3D56B4FD3CA0F803BDAD59543DFFF6AB3DF3FFB9BD7AD851BD4CC9713D4CE03ABD6456F0BCACE88EBD302B9A3C2BFDE3BD8A86223D2E970EBD3E02AB3D9D3C44BDD48D66BC98CC22BE2B7A4C3D9AF1B13C52CB68BD074C4F3DB899A1BD063404BE96A23FBDB490B63D7356B6BDF811C13DA21A523DE72974BDE1203F3D08C78CBCCE40133D1542833D62C7EDBDAF277E3DFDFCFD3D54F2B63D50F19CBD3E1023BB02CF5E3DB01ADABD8971693D08D6EABAEA82D0BDFF863A3DCA27D63D11701ABD3F93CDBCA46592BCE1552EBD7CD0213D76AE293D56AF54BD9293A9BB5713AA3D9D8D2E3DE2FD903D84B70A3DFF948CBD0234AA3D836A203C8F4ACCBD8953FD3D7CD1033E148C01BE403516BD3C71EBBC520382BE5465B2BDA0458ABC75C9BE3D47B50DBE2CB9993D18E489BDFEBB48BD4D9D19BE506EE33CDF6A893C164077BDFCE40FBE2120703E1091E90ACDE1D4BCE5807BBD070DC03D4372CEBD608C073D81B1E3BC7A844CBE274ABBBD6C6A5ABDCF6BB9BDF2235EBEC038403B097D03BE0AA41D3D0AD325BC20A4173AB0A8283EA4B2DEBD88C8FD3DD41B6B3B1E0B32BE10DE27BC70EB98BCA84DAD3D00471C38F07BABBC21DAECBD960427BE49E5B9BDBA1C7D3CA4EA123EA60EE3BCA97BB43C08B4DABC64A390BE3212453D1358E9BD24E9B73D9A5654BDD0A1FE3DF4094D3E76BDE33CC2470D3EAAC6BB3DD4D5A33C022B3B3D65A7583DB8D441BD26B4413E9268283D63E0B3BDF2E10FBEFF23ACBE8076D83DAF41863DCC279DBC82FBAE3D0068303D6FCC3B3DDEF94FBC53E1333CDA9F403DD6EA7EBD0056A3BDDBE5DABDCC28FCBD2E47E5BDBBC9663DC0C1CE3D19E295BC60782FBEAF4FC2BD6192AE3D8508B73CB315B3BCE223EC3BB93C663DA3BD8FBCFEDD703D687C073E2D41E23DEED8183DE8940B3D199AAE3C42FA8DBDB1BF3C3E965295BD3DFF533CBF90D13DE60D7B3D209112BDB4C4913DF679083D8E0F8CBD40F8EF3C90ABE98A4BFAE03D2A310DBBE4090DBD0223E93DDA705E3D2DE7FA3C112526BDDE49863DDA6D103EDFEF86BD175EA33C50DF05BEDEDF253E2A21ADBD6813B43D703E853E4988B1BD085C3F3E3FF2ACBDC46E24BC6505A0BD1E34A33DA73E513DB89AD2BC90FEA3BCDE1E9DBC17C7C23DB8441CBB16A8653D53FC5E3D5A44193BF1D769BEC07C5DBD9F551C3E8563423D7186E1BD4490453DE5468F3D7483B0BDB810093E320D53BDBE5AFB3CBBFEE6BC6EBD02BC191272BD5BB59ABBE4D30D3C986C11BEEABC01BE4872433DCC9E943EEC710A3D80F0D4BC124631BD2ADE523CEE00983D0E9E96BC563189BDBE2E4EBEA6DCEBBDCC08E43C139CBE3D3A75873CD578ADBD6812D63DE72F043EA7DFEBBDABC6833DB0B4363DC0CBC3BD0A1850BCD27110BE52BBCFBC0FDB7ABDCCCD0BBD6FD3ECBC8A061BBEAC89E33DE2D1023E3483AE3C28BE2EBE73EBC9BC52E786BDE781733DC8421CBD357A243D5AD54BBCC3315B3D6F43323EC3C0483D9CE2183DE4B2293E1518013EFCCC073E74AD3E3EC933D9B39912223E8EABABBE8E183ABD7122FE3B7E607A3E85FDCFBCCCE89A3C029E0BBD242E133D40FA023EB4E31FBDD00B463EF6159ABEF456F83CC3A351BDEA59B33D2CB0533B396C123E126E803DE8BC53BDAB495BBCF3A8923DD4AF42BD6235DBBD834F71BDA5C5463DCAADE3BC4C49D83D11BDD4BD60B74FBC591CC53D54E7F0BC5BC20EBE58EDDBBD3F1C233D7AEF9D3BE495B6BC32C35FBCF6D4C3BDBB68F63CF27ABA3CC3E29FBD23D66A3DE4EA2ABC1E352CBDDA676C3C1210113E603786BBA629933D2872CE3CDB232ABE8AD4283DF67A983B2C1350BD9D2BC3BD70B615BDAA8EA73DC17783BD8833713DC2167CBD9A11A73D8AB436BDA7C991BD9CEAB33C,'2026-12-03 06:59:03'),
(45,'Tên: Kẹo Dẻo Cà Phê Sữa Dừa Thuần Chay. Danh mục: Kẹo Dẻo. Thương hiệu: The Sweet Lab Signature. Giá từ: 47000.00 VND. Nhãn dinh dưỡng: Gluten-Free, Vegan. Dị ứng: Không. Thành phần: Cà phê Arabica, nước cốt dừa, pectin táo, mật hoa dừa. Mô tả: Kẹo Dẻo Cà Phê Sữa Dừa Thuần Chay được chế biến thủ công từ nguyên liệu tuyển chọn, phù hợp xu hướng ăn uống lành mạnh tại The Sweet Lab.. Calories: 295,0 kcal, Sugar: 20,0g, Protein: 0,8g, Carb: 60,0g, Fiber: 3,0g, Fat: 5,5g','bdd440264f40154db2aa88bf117301acb8f80be89f6c304494ce88034622b02d',0x68B353BE510D6A3D2349613DE45DCCBC6AA046BD0293B03C27FA103E38AD9A3D78B2473CA49A2ABD7070B13E87141DBE57270FBEFD2BBEBD7E0A643B7A78C1BDF1903D3DE8D00D3E47D631BE06B42FBE7F95AE3DFB2923BDAFBA75BC6DC8183E51C754BCFA2E61BD5F4A0D3D6625E23D1313A3BD8E97D3BDFF1969BD12AE533EDA7C473DD6318ABC16ADBC3D865EE2BB642101BDF5C468BEB135093ECD5BA3BBD007F6BC84AF17BEFC772ABDA2CE41BEB7C1CF3C01E53E3D016F1BBDB3B4383D6F358C3D698D2FBD7A8594BD16694A3DA28A29BD4DDAABBC073385BD4CFAB0BDBFF0DBBD4937F23C8EB4BD3B4655093D82026FBDEF7B853D166812BEF5F9C03D0DF06D3D8008BDBC8EF9C53B807475BD788924BE842EF93C119C8BBB753892BDD0D9EB3DEB09B23DAE85A93B4020943D066E5C3BA01BB4BC69C9CB3C68B7DABD526AB23D6C758F3D778F063EC44228BD07F38ABD5CFCA3BAE4FFEFBA845E963D2C78073C09E13BBE7CB0883DAAF8523D096027BDD4948E3CC89D22BE4FB7A23CE64B50BDF34657BDE64688BD74E6093D14396C3DBC6A863CCF51D13DD309F0BC6CF47ABD19E7CD3D42D732BD4B321CBEC486483E26C9103D3B5644BD097BC8BC8AE445BDEF454CBE2CD235BD1DE9513D5E36993DCE4108BED68BB53C1976B0BD3C8B85BD4FBEEFBDA674AD3D9492A6BD3F120DBEAB9B2BBED6BCBD3D58A8010BF664123DF52D323D33A1EF3DAA6232BE3430C93D9A8B1EBEDAE71FBE59711EBDE750EBBDFF50C2BD3EF3AEBD24513CBCB4CB78BD1137643D0E73C9BC8414833D210B9A3D3F5EC5BDF2F4C23DB2435E3DE5030ABE3F6748BDC4A0A83D8ECF9C3DD850633CF92B623C81C2B2BD4C06853C687AF43CBA7D993CAC62DF3D70348CBD5A08E5BBD6F67ABD8AA47CBE23EA9DBC942CB1BDBED0A73C692A3C3BCAD1B73DF8BF333EBB78EC3C958D343E044FF53DF7D51ABDC906563DD46F6DBB4FC381BD28FA6A3E9CB1733DB7B245BE2991DDBDA1C583BE1ECAC33B92A9923DED366FBDDCF9D13D61FC233DD4EF1FBC4BC312BD78292C3DFEE8AF3C7DE7B8BD0A4E33BD9C850ABE463E9ABD034028BECA622E3C8340423EAC8E15BDA1DC4ABE9A9088BD64B4573BDDB647BDD332173D6C88C3BC3312053EA0B80EBD86D4BB3DD285DD3D2EA0F73D8A98133D6FA8153DB99CCC3C9A179DBD5C5BFB3DD25176BDF8AF7DBDC780D83DE08FFF3B1632C2BDED19983D22B3DE3D771BADBDCC2F23BD356DFE8A1CC9383EBE40923DB09385BC3D1F3A3ED5F08D3D1F3D08BD23A9AC3C2BE0413D9484353ECC85F9BBEA725E3DAC7722BE7220243EC2CCACBD0B95AA3CFCA5333EAE6514BD30CA1B3E983E4DBAB6CC85BD78B59DBD736F0A3E6259FE3A1F8E2F3C800413BCC7607ABD00D78A3D9258CEBC7231973D3167A43DFB42743C86FF67BE0BBDB0BDF92E0B3E5FE51A3DB68125BE1FC6003E8CD46BBC42B52ABD6DE93F3E059568BD174C913CE2755CBC366D3ABC6C9586BD84D7FFBC41EA193D4AB5CABD5F6E1ABEDBFFF1BC480B963E3EA57B3D9BDCD5BDF6FF8CBD3A369FBCDB74163ED67C553DB3D3663D2CCB30BE4BCBD8BD663BADBC8DDAAF3BA50E483D7C5A1DBEAD9A693D6B3B133EA0B1A0BD25737F3DFBC5F73D36D09BBD8E9E393D9A6D0CBE0B2FA2BD99E2AABD2A4AD3BDB34142BDC0221EBE6B806C3D0F1A8A3DA8ED1C3D93C564BD5A8110BED29BB5BD81BF823DCB1E0F3DFC3E86BA432C36BD11112ABC1E03833DD6EF0D3D40302B3D98D40D3E9F2A243EA3D10F3E5D9DEE3DB755D9B3140BF03D227594BE178923BE54D54C3C60EE583E9C0F80BBEB8E253DCABE01BECE198A3C7460363EC8F3A4BC9544BF3D1088AEBE544EB13D0088D7BDB9CFEB3DF43112BD82863E3E338B3B3DECA2D0BD5A7E613D83676D3DAD4C4DBDA5E6AABDF90C46BDBA6D953DAA794F3D180CA63DBF6D39BEC75598BD258D4C3D1C3557BC30B300BE117912BEC21FC63D8BDA363D4B475CBD7545C93ACB6328BDE1ACDA3DB0F5D63D9BC6363D86670ABDCA2FEE3C54A4F0BB15C688BB1283363E9EB8C73CBD51113D713E49BCEECDC9BD202960BD72A2463D16EBCBBC7C5ED1BDE802223DB463B23D36E8F5BD3A75423D11D5053CF6FB6E3EC0CA533D73B5303D4DCF6BBD,'2026-12-03 06:59:03'),
(46,'Tên: Hộp Quà An Khang – Socola & Trà Thảo Mộc. Danh mục: Hộp Quà & Combo Sức Khỏe. Thương hiệu: Sweetie Present. Giá từ: 450000.00 VND. Nhãn dinh dưỡng: Gluten-Free, Vegan. Dị ứng: TREE_NUT. Thành phần: Socola đen 70%, socola hạt chia, trà hoa cúc, hộp kraft cao cấp. Mô tả: Hộp Quà An Khang – Socola & Trà Thảo Mộc được chế biến thủ công từ nguyên liệu tuyển chọn, phù hợp xu hướng ăn uống lành mạnh tại The Sweet Lab.. Calories: 480,0 kcal, Sugar: 18,0g, Protein: 7,5g, Carb: 42,0g, Fiber: 8,5g, Fat: 30,0g','f74acd30223336c49b625b6fdf7527871b47acf3ee8052c341484d6acb23a550',0xCFEC2EBE5D3E2F3D10FC82BCC5E88A3D6A2FDCBDB148023D882A723EB944E43D23E6B53C103E17BDA601883E497119BEA45D05BE5678A8BDFFACCC3C027ED7BC904F80BC329C113E1333CCBD748486BED766A1BD66C304BD0E83D5BB72FA143E338693BC0BED07BE3E9727BDB316A43D5942AABC6AAFD7BD4EF38BBC6C97BC3E46C1693D85BA7FBCF98C303DFF348BBD9889C43BD1A846BE2C009F3C220501BDEC067E3DA3E603BC7C240BBD0A44CDBD7DD4813D2B96683C4CE6AFBD3A16A43DEC816FBCA58B953D360C08BED3A4863D197A9FBDFC1BB03DE1A14CBD88B3FFBCB40AFDBCB8C955BC907E2E3DEFB8A13DC6A6E5BD9278613D1F5011BE4EF0C03DB2FBE03C427A34BD39AB84BD4821C4BBB5530BBE6585253C4C26733D9AB623BE6636C3BBC1A3843DCD45DBBD73EDC93D8F120FBC607668BB00995E38DECE60BDA9A498BBE33B573D89652C3E38048FBD086DFABDC0855C3D99E0D6BD343F8C3D7526133DAA62D6BDACCF53BDBE35943D8EB68B3DCE4998BD775BA33CF24FDFBC9E4F59BCE68B0DBECB9EBFBD9490BB3D6A11883DBED8963D3204AA3DB669AFBC50E838BEBBAC4B3D7EFC0F3DB2D2FA3C80FCBE3D401BFD3D4E7543BE278D0B3DB8FBB1BC701604BED5123ABDF02C943DA0E5553DAE1B85BB8D49BC3DFCE8573C956592BD9EDB0ABD885C4F3B4F67ACBD0B1207BE5C9F01BE2486E53D191DDF0ACCA35B3D0B1C193D4EDBB83D6195613B8AC28B3D586493BCC94B11BEFA565BBEA67F85BDB8BB433DC56035BEAC90A5BCBFEB03BE2D43EA3C0247BC3DC0E063BCA899A6BDEF37D9BD1F74423D36D22B3C0AF609BE6842543CF509823D6AFE943BFD802F3D6403B03D70C46DBDAB3B8DBD597465BD9CFD0C3D6667173E0E7E6F3B6CB0AABD48038BBD624337BEEAAA61BD92A767BD2A6568BD893166BDF2BAF03DDC8FA43D581B13BD39F1103ED9EFA2BC48566D3A41DA01BD8CD45C3CA8D257BD4A8CA33DA866A23D4A6316BE4503213D0D1A2EBE9D15B83B5ABCEB3D5A00CFBD0729B03DB3AC0B3D296B33BB4797AE3D5C38093ED462C1BABC7E23BD2A7036BED96B66BDDD96513BF905F0BDD5FE9C3D7A6FBD3C1DD4003D0A3A5B3CA6C853BD58E7B33C3281743DB84BB63DF2320DBDF0AE0D3EBDFAFCBCC117B33B2AF4E43CD620EC3C1F7F16BC9FE8AA3C3C33333D6AB8353C4167723D26974CBCFEE48CBDEEEFD53C40CEC33D7C3489BD3959073EC3586C3D04AB813D925B72BD228BD38ADFBE9B3C56BA933DADB37F3CCFA8AC3DF72EC33C4476B2BDBDBEF43DED75D7BCE6FD473ED0BF2BBD246675BCF6177A3C87F1183EC4CED2BD83BA313DC9924D3EC4BD6D3D2106953D8E47983CE8D9993C9B7BC4BDF636B73DCCCA89BC58EEAA3C3E0B6ABC76AA2C3CDA73353E0258933DA4F03D3DB012CF393243A63D1DE37FBE114600BEB9F5913D2A7B6E3D02041EBEF4633D3E241BB83DAD6736BD5961CB3CB0F492BD81D172BC1F7AC9BCD823723D28FD77BB7A7B24BD5844AEBA8F5304BE1F881BBEBBD6E3BC05AE893ECB76913D2BBBB7BD82DA323D483609BCC075813D4393EA3C5AFD13BB497E83BE10E633BEB57E7B3D6CB0EF3D7EE82FBCD28E8EBD9C4ED93D8CF1A0BB5A0567BD68B867BDAD5AA83CBFAFEEBD8DA0BDBB44FB10BECD5FB3BD5E6543BD3ED144BD7BD3BABCB87C54BDAD6DEE3D5AD1603E0CBCAABCE56BA7BDED2C1CBD829E45BD8E62263DDDBA823DAC0DED3B038095BDFAE9A93DCD3D8A3E2F5E3C3D1C99513DA805DA3D6CBF263D6DAE053EB886CF3DEE63D9B317FEC73DE9EB83BE93E7D9BD48828D3D53B8DA3DE18A6DBC8CAFA9BCAD2AC9BDD87D4BBC8AF9D53D643E0FBC35A9223E9D786DBEE97F833D26ED3BBCA2BC253D67B453BD224C523E14BC523D2F55DEBDB06D8F3CCC646E3D7D8C58BB308E07BDA4B108BEE58433BD71416CBCCA717B3C307928BC08E888BC000E4D3BE17F66BCACE526BE812F63BE2A08313C87B6DB3C037483BDA42AE7BCF75A10BD6C2DF9BCF4E16E3DE29442BD692EBC3D18BCA8BAB680FEBDB2DB35BDBD12E03C0E121EBCD53A813D16CA3A3B0351A9BD5950DBBC4D6ECB3D19638A3C3102B8BC103616BC0A2ACB3DCB7BF7BDC70B403D1B191C3C6C53293D27E95DBDF8EDB5BDC695B4BD,'2026-12-03 06:59:03'),
(47,'Tên: Combo Eat Clean Dáng Khỏe 7 Ngày. Danh mục: Hộp Quà & Combo Sức Khỏe. Thương hiệu: NutriBloom. Giá từ: 385000.00 VND. Nhãn dinh dưỡng: High-Protein, High-Fiber. Dị ứng: TREE_NUT, GLUTEN, EGG. Thành phần: Biscotti nguyên cám, thanh Granola, bánh ngói hạnh nhân. Mô tả: Combo Eat Clean Dáng Khỏe 7 Ngày được chế biến thủ công từ nguyên liệu tuyển chọn, phù hợp xu hướng ăn uống lành mạnh tại The Sweet Lab.. Calories: 435,0 kcal, Sugar: 8,0g, Protein: 14,0g, Carb: 40,0g, Fiber: 8,5g, Fat: 24,0g','3270c146cec5a9d52d0e443a3e890efb25e6197590f9cc6b8ac6003318f8b857',0x14FC0CBED8D30C3D0712F93D8B59FCBCFE3A0CBECB8DAB3DC416733EB25AF63D9E6E9D3C2BD65C3B1D5B623EDA48D6BD5ABB07BE75A716BE50520ABC7E71DABD2270923D9EBAEF3DA60158BEC27135BE44E4923B1F7E32BDB5609E3D6B020C3D24D39DBB28BFBDBD3CB2EFBB3AB1CA3D983E1EBC554434BE6022583A8E5F5E3E17BCBC3D58FD60BDBC4C1BBB684385BDA35C4EBD6A2D6BBE105DA23BBA512D3DE067D33B428139BD635C9E3CFF7890BE0A9DBC3C526CAB3D3FA74DBE500BC33DF49F983D4F8EE8BC8D9224BEEC3B833BEF925DBD5491AF3DA534FE3D78CF35393A333FBE10C4AEBD6149BABC0BC0A8BC5EE6EABCD4B4693D089046BE2C1C1EBD19A22E3D14DEAABDEEA2093C8C5376BCC76EA9BC24CD593DFEC3BB3D5B4A40BE8E34A5BDEB6B813DEA89C8BDFD49D93D00057B3BE118A9BDCA0838BDA02CDEBDC05E8EBD4CAA383E5E1B8B3D89B5ECBDDBAB7DBDCC8CFC3D818C33BE64DB1B3E720A953D3E2FE0BDF0C9BEBCAB3454BC85018B3D0EF00BBDA6A8CDBD213AD3BCB655103CBC2CF4BD066726BE7658FD3D921F053E44751A3EC539C83DE5CA05BED80496BE002827BC7154353D32920F3DB81DE53D144AF93C77A693BD7100043D8522AA3C928FC6BD989399BD34A7D13C273FCC3D0DB4CEBD4F8AA2BDA8A0523DDF5194BC383937BEAC65B23CB376843D226DDFBD31F7FCBD942A3A3E0ECCF70A4D53693D022988BD1A72D93D60C70B3D891CD93DC3048DBD5B2E56BE1A3CBDBD8AF279BDAA2534BC776E1FBE114BCFBD3D232BBEECD7ED3D48F3683A2B152ABD707F9DBC3CAA9ABD7202833D5F5B7F3D28A49C3BAA794F3DF9999CBC1C66353DA18BD43DDABE963B3CDF1DBEF4438CBCAE45B6BD93D3213D62CCDC3D10AD20BC2E93A4BD706A063DECC164BE6EE0EABB7794BFBDEEE56E3C62E4ABBD07D4EB3C8C341F3E3AC0ADBD52482A3C51D6A73DED92803D26FB063D8A28E83C41A8753D7A051A3E67E5593D4CA3D2BC1AB1863CC6CCA2BDE9EFE53D729727BD557B6FBD0ADC103D241B0A3BF81C3B3DC7DE193E2432A03DC6EF6F3C680EABBD40AB643C407EB6BDF2BCC9BD5788B0BD8458153DC489D13DAA70C53DB9C30CBD54777ABD4725DA3D35A0823D8A6DA43DE0918FBD75C33F3DBD4195BC3A9E223CB34B323E9201F63D6671D9BBF3EDDABD097B853D6207E9BB7CD8303E2188B8BC41401CBD48DE093E30C0C43D9C63C4BD9894BB3D42A3323EDAFF9EBC4CF7FDBDF29AF98AF590A93DC62DBE3D67AB4FBD540C633EBC2FF33D509223BB082C963DA2D3873C728AAD3DD97BB9BDD2EBFF3DE9539ABD2C6AE73DE0702CBE5213013E498D5A3E80A93CB91033503E647A7ABD663D503DC839A5BC169738BD68E6A83967DD5E3DE2D904BD8A2E3F3DE849CE3D3EC5B63D069693BC2ABACE3DD104D53DDB84EEBDB97D1BBEDC18343DD00C613A7F852CBE519A253E64903DBB9DBB36BE0675C63D005A58BD1E09023E6F9C01BDB41A833DB0C106BD767304BE1C016CBCBC2B49BE5EB2D0BDE49BDABC94977E3EF6C45B3C1CC2CFBCB2F2763D8527393C38900C3E88A9843D3690FC3C82530EBECA267ABDB33B11BE1D03353D98C507BDF80000BE800D3C3EB07CDFBC11E3A6BCB87A633D302217BC873210BE0ABA0ABECD6D57BEEA25253EF22D02BE533115BD0B50CEBD5C8A9CBDF0C32D3E60BF223EA1A9A13DD00F13BEC22D0FBE539283BD6959CA3DE876E2BD2E0BF03DA13C14BE27B4613D97FD573E0C54E03DA21137BDA5CEB03D5586463EB2EF113E470DCD3D4AA4D8B3BC6E443E8C1AC4BE7274D9BDEAF6A93CF2BBEC3D0F7DC2BD53741DBE9742713D7954A3BDDA5FCC3D36142D3D7791313E46EB94BE4C59A9BA000C9737E6360C3DE7D78DBD5659993E6B335CBCBB211BBE41AE433DEE6B91BC7B26263D8D12643DD7C89ABD3249A43CEA722FBD8AAAF13DAA56DFBCB9CFE13CD2B5A13D2258D5BB9692DBBD212786BD8A19F1BC02AC3EBDF1FA4BBD5BC9323D366BCBBDCA21973DCE66223DEF81AABD70337F3BC678243DB29AE1BD793C22BE8C68BFBB9773A0BC3C9CC83CC5C1ADBD751AC4BD11F8AB3D771E663DE16D1EBC7E634ABDB1E3DDBCE3E0E83DF621E9BD84ED343D8815CDBCEB2B113E6A8C903D0C43A2BDABFF81BD,'2026-12-03 06:59:03'),
(48,'Tên: Set Quà Keto Low-Carb Chuyên Sâu. Danh mục: Hộp Quà & Combo Sức Khỏe. Thương hiệu: KetoFlora. Giá từ: 420000.00 VND. Nhãn dinh dưỡng: Gluten-Free, Sugar-Free, High-Fiber, Keto. Dị ứng: MILK, TREE_NUT. Thành phần: Socola Keto 75%, bánh quy dừa Keto, cracker hạt lanh. Mô tả: Set Quà Keto Low-Carb Chuyên Sâu được chế biến thủ công từ nguyên liệu tuyển chọn, phù hợp xu hướng ăn uống lành mạnh tại The Sweet Lab.. Calories: 500,0 kcal, Sugar: 1,5g, Protein: 11,5g, Carb: 15,0g, Fiber: 14,0g, Fat: 43,0g','a1f10874b8db04039d987abeb606f68e1cf76d1f5addd82362ffe869326d9250',0x8CE608BEDA165B3DFADAE7BBE3AB14BD29674FBE7DBAC53DCCCF1B3E395F0B3E7675C6BD7AE362BDF01B383E2DD63DBE140A20BE06165BBE2CB28ABC4D2B50BD6D71A53D51C7A33DC54939BE56DF2EBE9285913CC4F268BD5AF96D3DC0E5193E4B4814BC2FABCCBD5F83443C7C8DA93DF286D1BD922B2DBEB0C2A23DD107683E58C0083E028CB4BD98FDF73D66D9E5BD34B251BDB88E6ABE082CC83A69040BBDAA0F67BD1E90F3BDB4D857BD720BC5BDADF8B33D9645A43DA9E907BEE9C3573E5412C03D82E1E2BDAC969DBDEAE618BD8CAF6DBCEAE4543CDB28383D4087633D9C6C4CBE8DA0AD3CF88FC83D0A3790BC8C0ADABC19C9E43D48532DBE71B0993DC02A593D596AC9BDD7F915BD5A50E3BDE0963ABE1A3C0E3EFA9A853D49690DBE6AA2D03C5CE7FC3C669EFABD7A25993D4C97C33C61868A3D46F614BDB7F8B43C00A0583B08AB7F3DB05C353E760329BDC75A9FBD8B7F833BFEB79FBDA621833CB579FEBB1233D6BD4291653D109C9D3D2674A73D51948FBCF0672EBE01B1133CCE67EF3DCA303EBEF14CCDBD106AC73D73609B3D98D120BD15B1F53D939F60BDAC556CBE17E194BB5880BF3D1F8542BC6CBCF53DEAC0923DD72495BD41C38E3DA202D6BD808A45BE3146DFBD5859383A7AC6AF3DC9B3ACBCBCD68A3DBBE653BCA49F03BE0C0F03BD25739F3D6AEF89BD76A73DBEAA5F06BE19DDF13CEB7BDF0AC4DDA73DA8BDE3BD0BDB143EA60AC8BD361B173E9E748EBD1EED50BEC66E46BE4CF2EABB0F5062BD4CCF4EBE323ED3BDDE2898BD4332BE3DE16DB9BC825340BDFD9304BEF27442BE7F77E23D6D8BFEBC1B561EBEF10FD1BC1CD1B9BDD8AD0B3D06D1083C2B32AE3C0E9991BB109FC8BDC8CF5DBD9A499C3DCC90313DC1708D3DE82036BDB2EBBBBDD00E63BED1C906BCB20207BDF4ED1B3D6DE724BE3F93B73DD21FD33D565CB6BD7CE8B63D31D289BD32BCFD3C982C7F3C46FCCD3DB9D2033EA118393E9026163E44950BBED6CB6FBDB0FD5EBE94A6E93C3ECBFE3CD300E63DCA43273B063CD03B69465F3DF83A023DC7F5953DCC9CA83D85D83F3DB15E00BE26474EBEF9CA1FBC00B560BE89F2B0BD3A5B5B3D6255093E0CB1DBBD15A331BD72FA313EB800933DAEE1A73DEEC8C93C730DF23D6ECF363DF5F8843C1E74D83D82CF143E4E8589BCC0D0D93D0033AABCF670083E4853613DB9E0CFBD30E6723CAC21B53C6F24313EB3F1D1BDB4473D3DE99AA93D4238C73CBFDDD0BD51FCD58A7E3F443EA6767F3DAE853D3DBBD5813E7DDF103E8861483D46348D3DF318BBBD7634523ED8D5DDBA071D743C583E2A3DD3C6E73DED2E27BE1D76E63CD660F03DA4C7993C662B093ECE9F10BE8F4C953DE376BABDCC515C3DEDF451BDAF1B8F3D27BBF13B3CB7A2BDE54EA63DCCA4143EFE08FB3B47897BBCE987953BC45780BE62DDCCBDAE645C3CB80161BDB54514BEB2E6093E103A03BDE40006BE9308D33D1EC422BEEDE9B93DE8E176BD6FD34F3C20F32FBD9434AABBFD26B43CB4C561BE7CA3DEBD60660CBDB2FF4D3E8622AF3CE0C6F7BB44B8453E13FFD43C97A6A43D48AC2F3D04CDD83C0A14D3BDF0F9513CA4729D3C0F98A93D8AB2A4BC74EB07BEEB4B903EF3808FBD5E4FDBBD55C3AB3C392E213DBE8E84BDAD7854BD00A045BE8D67DE3D3F77353DA13C3CBDACBD01BE3FFB84BD5A9DDC3D5C40393EFD280D3EEE2CC13DBB6173BD66DCC2BD6659D63DAAD8203DF6BBAE3DF17D87BDBEF2253D8566533E13D2203E0057F1BC6B18623EF9F5D63D3B0C8F3EF31DCB3D9874D7B31F8F2E3EDDE79BBEA3D5ACBD385FBB3DE15D353EF715813C391424BD8C4E44BD6E7097BDB3FE3EBD279427BD5101583E204095BE217D063EF25E82BD948F153C981EFA3CA110733E6DB2653D3D6050BD9A1D12BB0F61583D623E123D107F7ABB94D6B83B4ACE91BD76F90D3EF8B7263E3DBFE3BCAF72A23CDCA15BBD59B3A13CB90067BDB4F3CFBDEF7711BE0291D23C3FAF08BECC55143ED6498EBDF29AFC3D079ABDBBAAE3ACBD4BF8EC3C7CEA69BD2CC20BBEB63DB7BD81ADBFBCEEA6163D79F6B0BCCEB8B7BCE86D84BD5EF0993D1AE63E3D16FEBD3DC0283A3D1057553D5BABF03DD91FC9BD9F1805BDA0095FBD8202203DF02B513DF90F1ABEB23D943C,'2026-12-03 06:59:03'),
(49,'Tên: Giỏ Quà Mây Tre Đan Sweetie Deluxe. Danh mục: Hộp Quà & Combo Sức Khỏe. Thương hiệu: Sweetie Present. Giá từ: 690000.00 VND. Nhãn dinh dưỡng: High-Fiber. Dị ứng: TREE_NUT, GLUTEN. Thành phần: Socola Bến Tre, kẹo dẻo BerryZen, Biscotti, giỏ mây thủ công. Mô tả: Giỏ Quà Mây Tre Đan Sweetie Deluxe được chế biến thủ công từ nguyên liệu tuyển chọn, phù hợp xu hướng ăn uống lành mạnh tại The Sweet Lab.. Calories: 440,0 kcal, Sugar: 16,0g, Protein: 8,5g, Carb: 48,0g, Fiber: 8,0g, Fat: 22,0g','5b0addbeea8273b6f9d2ea7d0af478d84d9735722aa380e0b7e646eceac41df5',0xD44912BECD156D3C5AF4E23DD738CDBCA11337BE8258063DC340433E3ED0AC3DF2B17B3D1D49433DA676933E26F717BE20CADBBD26189FBCD61EC83D1A1E48BB04F7983D66827B3D23E024BE07D3B3BDADA796BD98EF32BD186B36BD64C1AF3D76E79C3CA0B608BE144E99BD9BCAEA3D34531CBD953315BDA9333E3D519F803E636FC83D9052833DA354963DF83126BD225704BEDDDD84BE21B41A3E915B123D6EEF87BD3488BEBD4253ACBDC0ACF7BDCD8F923D4C3A343C7A58BBBDB6B96D3B83F98E3CD9186DBB24F500BE3EA69C3C6C4E9BBD928C5C3EDE2E3BBD8388AEBC47345BBDD78FDDBC92F2D63C5AA35A3C2AB609BE0A63A33D12D173BDDDDAA9BD1E116DBD763E94BD8AD98ABD750E833C58E70D3DDEB00A3D62433C3E1E485D3CA5A69EBB34E9D43CA0703ABDAED483BC83B88F3C4F69453C65D9473DE2A0DCBD8A64E7BDDE49A23B27F03B3EE70939BE50774ABE9A58033D5651EDBD197E033D4E10E8BD88EDBCBD3430D4BC987E653B0CB7AE3DBACD4D3DBF9636BE0D4895BDB22A4C3B0B7764BDD9FFBFBD8159D63D4A542D3D9DBA373EF268693D5CF94E3D77623CBEE203653DC051A93D15DC80BDB51CA33D62E7AABDF22F47BEFE63B0BCDCE3993C5D9913BEAE78E4BD360041BDE4C1083D17C6B3BD83DC9A3DDF5C293D8C0485BBF480EABDAA67B0BD573BFC3C186520BEC0DEBEBDBEEDFD3D0DDF170BE9969F3D4A88AF3D3AEEFC3D6DF4623D3632213DDAA8C1BBC44F00BE75EB0BBEEE6993BD0B27A9BD5E973CBE264A563CC28EFDBD000D25BD45C0B83C2006BCBB2A0D1E3BF0D1DABD4F1E8C3DD959D63D5C73CCBD3F574CBB926E95BCA4202D3CD0756F3A0850DF3C27A88ABD4C83A1BC20D14EBD3A6D3B3D2A77F73D4A4E063C108FEB3972470BBD5A8D19BE195EAFBD72642BBCA496143D7F50A9BD39D3043E56035D3E652510BD115D3D3DB65E1B3E06CFF1BD7F91C03CA9CAB43D0F5A773DAEE56C3E6398C6BD62D0CEBDA9A99CBC7C565ABE28DD093E60DF78BDA268A4BDF0E33ABCD09FCCBD84AE34BDB57B6A3DDB78393EE3FE01BEB205E33CFAA724BEECA3D8BDED072CBE6378FBBC6D4EB33DF436263DD24E7C3D60B3FEBDF85801BC88CFA13D4A3497BDECE6DA3DEE0601BD4E26823E24EC31BDF147793DD8CA49BDF4C5913D2CDDD43DF6952D3D379B0A3E770C5DBC0D2F5C3C4A8E0ABD086AAEBC7AB619BB7E61033E950EB3BDACE0243E74C4143E662D8CBC6FDEA2BDA3830B8B4B41983D342F253B7BCD4CBEDF35A13DA3B0903DE415CF3C0AD76F3D7805773DB287063EB3A6603D74B63C3D44393CBEE9BE483E50F817BE2A9AB6BBCF0C593EAC71853AF857DA3D50AA403CB0BB39BB8E9E6EBD4239CF3C2E8189BD71912CBD58A1C6BDD043C73DBCD2B33DC9D4083C80DA053D1B05A93D6986943D037798BE80A871BEB604003E6288883D29E0B2BD2A8CDE3D68C6C03CBCD9D6BD71DBC33D5D2C88BD8230BBBB1374D8BC727DBD3D4134BB3C315B95BD57E5FF3CC55717BE747EFBBC283AA33D6443823E2CC7B93C2D86B7BDA822563D3BE0F3BC74CE1DBB80BA123D58FC9EBBA0961CBED8BF88BD16470EBDA48B1ABC6B8586BDDC706BBDBAA0853DC451D43BAA7FC4BC9CE080BD27DDB73CA35316BE166E583CA785F3BDD99F85BCCFFDCFBD9BB9F4BB986599BB11BF4ABDDF3F633CB7432B3E66095B3D066E62BDE6A309BDB98D93BD2E49123D57E486BD28BDE2BC91E78ABDB8CD0D3ED9438E3D403B9F399492313D7067003EAE67463E63AD0E3D8C0EDF3DC359DAB3989CC23D253D8BBE015A4DBE7E1D22BD2C980A3EBFAB0EBDB814E8BD4E2A9FBDBE89BABC622F193D9CB65B3CD23FDA3D006548BEFD33A3BC88DCACBC914C0F3DEC3EF73C2506833EA2D6883DDAAB80BD024691BCF743853D1B238E3C92B306BECEEDDEBD864AA73DE53B743DD2EEA83D784F10BE0123ECBC8B18E13D349222BBD3859BBDD8B6E6BD4D10BB3D1E08C33C8BB18FBD4014DEBC04EA7BBD80AAE83D4473E83DD34F9FBDF678FEBC282C433C9C46313D4CA158BDB2592A3E41B299BD28667B3D83AB633D713127BEE2384EBD146E503DDE6FA63B53EF71BD84FBC7BB2C3A943D56C536BC9D43203E66637D3DF2E0D43D1754AE3DAEC200BED8348DBD,'2026-12-03 06:59:03'),
(50,'Tên: Hộp Quà Thuần Chay Vegan Harmony. Danh mục: Hộp Quà & Combo Sức Khỏe. Thương hiệu: Sweetie Present. Giá từ: 495000.00 VND. Nhãn dinh dưỡng: Organic, Vegan. Dị ứng: Không. Thành phần: Nama socola dừa, bánh quy yến mạch, kẹo dẻo dâu tây hữu cơ. Mô tả: Hộp Quà Thuần Chay Vegan Harmony được chế biến thủ công từ nguyên liệu tuyển chọn, phù hợp xu hướng ăn uống lành mạnh tại The Sweet Lab.. Calories: 410,0 kcal, Sugar: 17,0g, Protein: 5,5g, Carb: 46,0g, Fiber: 7,0g, Fat: 21,0g','4f27b9115d3b2bbf8e368f9c313cb5ddb446e63b07d76202e2ef83dcdf640b0b',0xE70E4FBEFE25103CCDDCD53C4CA48CBD65600CBE2A96963D8CA1083E3FDC47BC48FA5E3CEEF69E3C7AF8923E59A816BE05235BBEE67C84BD73B33D3D8DEF973D9AF6D73C7B326A3E605312BE1C70FEBDAD040CBE2632E9BCF9D9FD3C23BD7B3E54B457BD4211D0BDF4CDACBB2BCDDC3D4C8045BB1595ABBDEC2D093D7579B63E8227E73C4647243DE78731BBF398BABDCEC561BD0A7700BEEE4D943D3CBD5E3A4C3BCFBCBE9CE5BD6AE1F93CCB3367BEC43A3C3D7CD8483B08FFBBBDD0D9CABC1664433D3ABD13BDE273F9BDFC88AE3DE89B44BD2606E33D848609BEBAE385BD528746BB46AB893D4FB99C3D7E5E19BDE50B15BC364E2D3DF0CA2BBE8B48BD3D55F403BDA75E14BEEDA06ABDA50B9F3DF773DABD99FA933D3478EC3DDB062ABEB4637B3CAEE9E83D989A64BD184DC33D34AD203D3D45F3BC3F58743D09E608BE0E29293BEACB873DEB65B73D2D582FBEE809C3BDD501EB3C45EFD2BD8804AB3DED429CBC775FF6BD645CA1BD8832EF3D18A9F03D70E6E8BD9F3508BD963B19BD6654C6BB939FD1BDF06076BBE339AF3DCA86593D2A80113E24EFA2BC63824EBD4CF531BE35A8443D6E44D73DB72217BDEE64283EFBCD943DF008B4BD22E2B6BCAE9256BC8E0F5ABE5424393C418D013EE29E9F3D2BB973BD6A7BAB3D40FDEBBCE8777DBDE59FDBBD8A79A23D265E88BD7F40B4BD323C41BE9177303E75DD0B0BBF9FC33D0E8D99BBFE3EB33DAA48B8BCBEA5513E9BF242BC771FC5BDA4EFF3BDEBF803BE42366FBCC2EDBEBD9A9EF2BC9D557FBD258320BC1772BABDD53199BD3AA96EBB9490E9BDDD5299BB4D13373B8BFF6ABDE1DD5EBC9756313DD03ED93D8E29D1BC326E30BDE56422BDFEEA9DBB128CA6BC7500823D7B49CF3D3FCB28BDEA1DCCBD08ECB5BD46733BBE1C88B8BCB993943C186A1B3D5DBEBE3DB5AA533D8C9A3F3EB30C81BDEA24973D5EB74D3D0A829DBD471D8B3DA52FA03D6E43A7BDD513F43D01F69B3D4B4B5EBE3995D4BC463170BE66EC34BCF16AB63D8A092ABE377F043EEB4B383C6FE59EBDABC01ABDDA11963D3C772C3C8390B6BD464F36BE4AAC6DBDC0DFE5BD98EF803BFF7A513DD4B1753EBC9F4BBD4A3AE8BC7C2CEABDD8785DBDCE6C68BD59E3BE3D3EF4AA3B201CF83D852CC3BD9700013E70FC553D111DC53CF12CAF3D773599BD23440E3E9B1BB3BCF20A0D3D36ED80BD85F6E1BD7022563DF2499B3CCA72E4BDE0ACFE3C8AC7573ECE7E7EBDEDDAA9BDC8B1078B55202A3D3E5C2E3EF6C9C6BD0914433EE5648A3D5E1CEBBCA58A9D3D15E7C43D5ADB3C3ED8768FBCC1E85C3D48CB30BEC782CD3D5EB67DBD9277C93D4C396C3E03ECBF3C2965EB3DBC83073DE4F8D53CAD459ABD3800823C8F809BBDF10BA83D7C1C21BB3485753DB90F383E8E0F553DF6CF1B3E4A4CCA3D4109A63DFFD093BEF00551BE4635CE3D323BEE3D3DFA3CBE1611563EB418243D313D3EBE0045B13C8753913CF4385DBDAA13B8BDEADE113D20702BBD6C2450BD334181BDC849ECBA31802EBE167C25BC9C0D9C3E5641943DAD7CF8BC9A304A3DAF7210BD6195803DF418F73D0439B43D8C0B59BE1DA097BD149A94BCB974803D473D7FBD7185B4BD9945903C3B8D8F3D1747ACBD528D473D125D233D2A6236BE941503BD255315BE20AB85B9AAAAE8BD232705BEC4DC33BD0CC2263D4C22FBBB2D53753E9588603D90B035BDBBEE02BED2CDEBBC7175A73BD4360E3DB23E693D6CB505BE0E55053DD4AD523E5EE99D3D2A6C7E3DAA38473D977BA83D940B673D31F2AB3D1B9DD9B30E1D183EF4A3C4BE0C37C8BC985EDFBBB6F7EE3DA88C603D3E1054BD4709DEBD60F922BDA188583E6BF1A7BB5445FD3D57F45CBE9C0B073EC94FB43B6CFB973DDAE8223DF03B313E3BFA413DD460DFBDCEDAC5BC6BDEA53D4BB14EBD3E3D40BE2ABA19BE9CAD963D6A7C54BD46A9A0BCE299CEBD006FC3BDF497E63D4A3C873DBE6830BE974C0ABEAA239A3C4069AFBAEC4EEBBDB08D44BDB7CA33BD01F61ABDDB03493DDA67A43D89FA883CEC20973B104286BD0C858CBDDA0E123E6AB8CA3B1AF2603B99B290BC558445BEAA5190BC2077653DC7AB52BD38280EBED253DFBC1621203DA74819BE25EC883D7C77D7BCDA023A3E6305023E407D3CBD17C405BE,'2026-12-03 06:59:03'),
(51,'Tên: Combo Năng Lượng Gym & Thể Thao. Danh mục: Hộp Quà & Combo Sức Khỏe. Thương hiệu: AuraBake Clean Treats. Giá từ: 360000.00 VND. Nhãn dinh dưỡng: Sugar-Free, High-Protein. Dị ứng: MILK, TREE_NUT, PEANUT. Thành phần: Thanh socola protein, bánh quy protein đậu phộng, granola. Mô tả: Combo Năng Lượng Gym & Thể Thao được chế biến thủ công từ nguyên liệu tuyển chọn, phù hợp xu hướng ăn uống lành mạnh tại The Sweet Lab.. Calories: 445,0 kcal, Sugar: 5,0g, Protein: 20,0g, Carb: 30,0g, Fiber: 8,0g, Fat: 25,0g','a1408ba4c7cc7877f94f4e3a7a2d8055daa751d995b40a2cb36bf3394e530680',0x171E16BE80AD483BFE81843DECFBBDBC8C43E6BDCA56963D3B923B3E682E1A3E3834B13B6C45FFBCBEB6693E38A31FBE8573A0BD787EC5BD97C1BF3DD3CE1BBC8D89303DA2B4C43DF25521BEFB4C89BE88172CBD4E82FEBD158C7A3D3259DE3DC005DEBDC58F96BDB2C995BCDFE19C3DF6B2473DDAA220BE8408A3BDB2E76E3E78394E3D32EDAABCE30E7F3C69461E3C1A5F07BCEE146ABE431D583B824C6D3CEE00BD3B4CAA933C20B8973D9A2596BEDFB1613D10D5AF3D0EC40FBE643180BCBC9EA63C4477C2BDE2E8D6BDF13033BC9B2288BCC387393EE06344399A55803CA824D8BDDE320F3C4A76A1BDC87AD53C71A6B5BDBBA8963D7BF5D8BDE6B1433CEBE3EB3CB528A3BD38803FBD0920043D74C1B73CC672283DE66D213D1F8E36BEA9AF193D7FA6883D2151D4BDA77C223E7896033D4921023D6A7F953D6613EEBDB8F57DBDBDC6743D753B5E3E2FBAB2BDDEA525BDFE10BE3DE0DD07BE06C09E3D9245C93DBDD614BD947907BD2BDAAA3DAEFD2BBD14937F3CDC9EB8BD32C425BC702EC9BD1ADCB5BD783E18BE2362A93D4244213E38F2363E3970413EF6E1A0BD99E110BE1847523B7619463D5ABFFCBC7126353EB308E03DDAFAAEBD79E959BD0CA6833DC23421BE7817F0BD304FD53C46892A3D569B8DBD50F216BE5412923CB58C243D50CF07BEB3BCA13DE60608BEB7FB1DBE0876D6BD47B13F3D30B3D40A8626EB3D224988BDC0E79A3DB3F36CBDD4E7063EFC2F82BD522693BD9F2039BCD95890BD065133BC0E4F21BED852153B996A9CBDA2C8193CAEB1763C0E8B93BD0A047C3CE93045BDA0C5F63C8702443D18A61EBD4E5CEC3C8A38453C691A393C21DC0B3E2E72863D679B0CBE275BABBD909BD2BD0DCC3B3D8650613C5B2867BDD3E5E1BDACDD86BD1CED62BEEAD3C2BDF8A402BDD1010ABD0C205B3DE2293EBD46BE813E30CBC5BD2C1AB73CB56DB53DBA47CB3B955D6D3D6A56603D6B0255BD45454F3ED9A7B1BCEEA0CABD57A10CBE86712EBEC1186ABC6A56303DFA7F02BE0BAB00BD5296363D5DB1D83C0D94113E3F73E43D25BE41BC339DD5BD026F2E3D4463A4BDD1A5E6BDAFE824BEDAC72F3C32C0933D2770C1BC8774EEBC4B4521BE4E44A83DF9FD5FBD6E94E83DD117C4BD1661B33DF06EB4BDF88546BB08F9F63D1E64C23D2E11083B413E17BE33FB003ECCF016BD322E1F3E08F893BBA24E5EBD82900C3E8FB9B53DFC9531BECA715E3C42E69A3D1FAC483DBEDABFBDF9F0D48AFE1DF53DE669643D57D43BBD1DE3EB3DE4FF5F3E2880543D0F811D3E66D1EF3C4079283E449A4EBD3D98003D1086BABD91FC7B3D58CA00BE2C7BB13CE9BC533E903FA7BB5DF31E3EB3D643BD43B4793DF4269BBCBA130D3D21892EBCB6F1C53C4FCDD6BD2A5A0B3E7DB09D3D8F871A3D3400583DA967363EB0F4D13A205028BE1BE6FFBD516F1C3D232B52BC1E3042BE828D583E5625E7BCF5CB31BE3633073DC408413D0E765C3B074E70BD76B7173E8EFB8EBB594657BDCCE6A2BD2E9230BE53B7D5BD44368EBD3CE3433E71597ABDA294CEBDCF93FB3CE8C8DDBD9AB69B3D72DAFE3C865521BDC02461BEDD5AB1BDEAECBBBD725B463D1180F2BD78BDD13B7C75F93D5E35C13D061BDF3CE4F5FE3C9849E1BC804427BE8D5E13BDA2774ABD853E123E90C883BD014B99BD64ECAA3D763922BD3888143D13EC243EF7C0E2BCCD2083BD7C19DDBDA6E15CBD4DD97B3D6196F8BDF734E13D4A5116BDC003D03D6F89D93D3F186A3C00264F3D9118E03CAF0FF33D99EF203E84DD043EB5C0DAB3A9E9223EEE0883BED6DCFCBCBA00483D1BB2A93DADFD56BD5F4537BD51C12C3DA024AF3C8B2A2A3E32DAD13CCAA7263E90C226BECC4A363D22764FBC40F8883D92D295BD69479D3E300E93BC801A27BED611243D06B505BDD6FEA33DD25EADBD10A295BDC54CF5BC4CEC05BE0A0B0C3DFD5DB9BD1238E9BA8C91A73D9EE616BDD6803FBCB03BCCBB29EF8B3DD659F8BC69823CBC9D8F82BDBDBD18BE9EDF843CF699B3BCB7B5DCBD56736D3DE174C13CDF7B1CBD61CCBCBDB4493B3DD75877BC9A52CB3DB00D21BA96DC16BE1B72043D5566D8BBF2921ABDBEA689BBB8051D3CACD82D3D279809BEC72FC53C8DE7FE3B6ED3173E0E65873B0D4E9EBC3A9129BD,'2026-12-03 06:59:03'),
(52,'Tên: Hộp Quà Tri Ân – Bộ Tứ Socola Bến Tre. Danh mục: Hộp Quà & Combo Sức Khỏe. Thương hiệu: Cacaovita. Giá từ: 480000.00 VND. Nhãn dinh dưỡng: Gluten-Free, Organic, Vegan. Dị ứng: Không. Thành phần: 4 thanh socola 70%, 85%, 100% và muối biển cam thảo. Mô tả: Hộp Quà Tri Ân – Bộ Tứ Socola Bến Tre được chế biến thủ công từ nguyên liệu tuyển chọn, phù hợp xu hướng ăn uống lành mạnh tại The Sweet Lab.. Calories: 550,0 kcal, Sugar: 13,0g, Protein: 9,8g, Carb: 31,0g, Fiber: 12,8g, Fat: 41,5g','436ad74a1bce9b796cf51ae62e644deb424ccf3f93956c3d5153564666a92859',0xB6A036BE9061443DC233DBBD582846BD5CF788BD91373E3D45808B3E8414033E62B4553DB8E0A1BA2A87603EECE5F4BD54820CBE4A428FBD1C611B3D2A4E67BCEE8AF13CC78C193E048E89BDD62B3FBE8088B6BD4D3CFEBCE424D53C97D8213E124D0CBDD0A9B1BD189EAEBC4C73A93D74BE52BD02DAC1BDED64E1BC0D7FA23EE1D8B43D36B565BDEA3C0A3D2C4818BE81E9FDBAD74A55BEF6B5E8BBA46F293C80500EBDE10A26BD9D6BA5BD08B600BEA5348E3D04B7113ABC6D98BDE9630E3DC8A3C73CB281843DA3C3C5BD0C65EE3D800993BD6129EB3D7AE0BFBCD5EEB6BCC69F57BD5A04A53C6A21283BBBA5843DD84C293A64E7F13CD08B22BE03C8123D7A46F93CBA6173BDFB04ABBDFE0E71BC47B438BEC695803BE71EEC3DA078EBBD44111CBB552E143CDA1042BD8A9EC43DC89592BCC85FAB3C09E15EBD442FCDBD1E19643D6AB03E3D68C80B3EB87343BDC26B0FBDA50E9E3DA87A57BD8593B63DA899F43C0CF2F2BD8E57C0BC6E65FC3D1AFAB03D97A339BDF291D23CD356583BABA450BDF1781CBE1335B5BDD534833D22AC3A3D22A8A63DC208983D5EA257BDC7F82FBEF88B4B3D419ED53D1C95043DE302473E2E03FF3D8803DCBD38CE82BCDB7370BC924A23BED0F9D1BD57C8873D6BF7533D25BE36BD7609AC3D8A6200BD400679BCC52B21BDE69AA63CC2478DBDD2B9B1BDE729F2BD844D0E3EB3ED050BE2088C3DFD03933D1339863DBC908F3C5A2B623DE46DA2BC5ABD35BE641E31BE2D1488BD6804E8BA9C8C54BE555786BD200B73BD3857C33D01B36B3DBCF986BC0CD947BC06221FBE4B4A0E3E75ABB0BB4809E7BD82898FBCA818EB3C956DAA3DB65FA53D78940BBB6CC911BE57998BBD4B636DBD847F133DEE94143ECCC8173C72CEB6BD9642B2BDE2AD1EBE2A09A3BD2A947DBB521EAD3DA8724FBD21DA2A3EC7B28D3D1EE03BBD65E1233E280E83BA2B57153D69CBA1BDDCDD873C02B07BBDD22D053E9A3E8D3D6F1045BEF805A3BA96065BBE0254053D592AD43DB9BFD6BDFB24413D6156C73DE52C6BBCAA62F73C82CC153EEF38143CE8EC03BDEB4204BE46B3C9BD9B89063DE9939FBD5E22F73C6B8AEB3D896DA2BCD2E89FBD23E8B5BD1152983D674600BD464F8A3D9A5387BC19A1D43D3E13BABD5DF68A3D29CB6B3CF83F8F3D741FECBCBAFFC03CCA59F83DA14533BD2421F53D4DC436BC7298C2BD7381C53C116F963D0FF17ABD67EAB83D3853E73DC9A44ABD872FA4BD6258EE8AAC80AF3D9AE0113EA43368BD3DFBCB3D22B9E9BA3C7982BD0992A13DD44C1DBDB15C3B3E6343EABC3CCBB93C880E64BDA040C43DDD34E1BD6F98E73C0D848C3E17B698BC3ABF983DC2596F3B929C11BC05BA05BD5A733F3C00E37C3DD00C53BDF7B686BC88E22F3C6AE8433E6ED7373D49340E3EC7B9803C1A36443DB8B087BE1372D8BD0C7B943DDDC89C3D7FA7BFBDDE69553E157E3F3D1648B7BDD43AF23CA600C5BD7CB429BC2FC2A2BCE007CF3C24E0873C88A1C0BD8126DCBCF18BF7BD182838BE76112DBD6D4FAB3E8B88B73DF500DBBD49EF6D3D73798C3D5FF41C3D20B1AC3C07BE9B3C2C908FBECE7C08BE7C64563DE975FD3D4F61B0BB033F05BEDDAF373EC3F39E3DD637AEBD86FA1C3D4E9C3A3D5A9C4FBD4AC5ABBCC12742BEC685E8BCC0FF74BDF11AE2BD755BA4BD7A5E0BBD3C71F23DEE5B553E2CC7993DACA221BE2F29E7BD288C60BDE6D0923D79B98BBC85B4453DB7CAAABDE85986BCED3A903E499BBF3D6AE5713D81CCB23D0F71233E9611D13D2EF7CF3D6A68D9B3845A103E338AA2BEE6D017BE07F6763D2C4A393E9075A23B0FF9D1BC364604BE2228073DFE74D93D305FD6BD195DBA3D3BC65EBE1844903DB26134BC98A1A43DCED6F3BC8CC5243ECDDE143D667700BE7665F23C17F36B3D64F68FBD681CF6BD3731CEBDD85A55BD51CD87BDCE81B3BD60BB46BDFBD410BCBC9734BDCC66F2BC4E0016BEAD025ABE9024BABA1E0C05BCE0068CBCE54EC03C7A9E77BD797674BD8E8BD63DEEE8A63B5065FA3A31ED133C84AC433BE6A5C8BDC8D4973D625495BB58F2153D4C5C5ABBA8819BBDF94E173D73B7F33D3772963DFF9795BDA23EF43C2B2EBD3C5623DABD8445D43D027034BC6C478E3C2400983D6E66E0BDACCEF7BD,'2026-12-03 06:59:03'),
(53,'Tên: Combo Văn Phòng Nhẹ Nhàng Không Béo. Danh mục: Hộp Quà & Combo Sức Khỏe. Thương hiệu: The Sweet Lab Signature. Giá từ: 340000.00 VND. Nhãn dinh dưỡng: Gluten-Free, Sugar-Free, High-Fiber. Dị ứng: TREE_NUT, EGG. Thành phần: Bánh ngói hạnh nhân, kẹo dẻo mâm xôi không đường, trà ô long. Mô tả: Combo Văn Phòng Nhẹ Nhàng Không Béo được chế biến thủ công từ nguyên liệu tuyển chọn, phù hợp xu hướng ăn uống lành mạnh tại The Sweet Lab.. Calories: 350,0 kcal, Sugar: 4,0g, Protein: 8,0g, Carb: 35,0g, Fiber: 11,0g, Fat: 19,0g','bbdc29bd5897be1c0fb8afa873b840d6f878cd1b3e73abcd5ca1cb87be0835e8',0x57D5BBBDDE7C883D4D72F53CB5D1E9BC1F608CBD3E0FE43D136F203E4B2A003EDF601BBD24792F3CEB58853E2E1CE5BDC2B005BEB726DBBD4B1000BDE00862BCAC665F3D8173BB3CD98AC0BD271925BE5ABA603D94B69ABD55CDC83D6E6EE73B6ABED23C32B76FBDEC60023DDAF8CE3D559CBBBC43BC49BE5AEE4FBD1CB8603E6E02A73DD6EA55BCB858453D37DC6DBD9CAA20BD5ED916BE723E473D2186D23CA6559D3CB353FFBDD34BB53C94EC6BBEA6A6D53C4CB0B13C8B1BF4BD1AC02CBCEE429F3CB072C03C087567BD00A512BCC4A340BD008AAB3D008C643D7D0F0EBD69A033BEA494C43D923CEABC20F6B9BC045A253C2022C43DE2DF73BE8D092DBD0443B03C11288DBD23DDF7BC0C042F3C377BA9BDA55DBB3C285B883DCE26F1BD0CDA193DB4A3F63C343273BD4599D43DC24BB63DA772A7BDACAC953B3DED9BBD62CC83BD62B6173E501BAF3DB613C9BD61EE13BE228EBA3DF2EF95BDF7BD1E3E388A4F3C764C15BE638327BDF2F6A0BDE6D5CC3C205CB9BB0058AABDCA8A843C4EA43A3DD48D65BDEE95C0BC0D118B3DF1E0D73D1C25833D948DFD3D6C74F4BD405948BE721E8BBC48F40B397B2543BDB07B753E64EEDE3CE228D2BDC387593CD73C62BCB2F6C8BDE0CB05BEE500FDBC86EA0E3DF3C4CABD306EAABAE676EEBC6F39BABC48790BBED122333D5B91D2BC0F9C0EBE04B094BD1312143E957AE10AB355813D78D7AA3C8C74953D7A145BBDE3B51E3E8C5AA3BD5B2237BE83F0C3BD450C99BD1C2C3CBCF3B15FBE34AB1A3C004CE6BD0CB9A63DA2D481BCCDB1783C17D0EF3C82C042BD53F96A3D5C836E3D7BEB22BEEA99C23D4C927EBCA2FAA53C08AC6F3DFCEE0DBD7623CCBDF1CD1FBD90B0E63CE807DB3CAFE3FB3D21E082BB987559BCB255AEBC0C6B76BEA09C13BA84CC33BEE29396BDD20040BD923C56BD747A403ECC9A19BC7BBE2E3DDC690B3EB4025DBDB59EE1BC60181CBD797739BC80F9293E04CA6B3D1ED128BE1BFC733CDB6F3CBE36008F3DCFCEB53CEA2A59BD9E12073D415E823DF886AD3D485A0E3E07FE683CFA690D3D9C7D8C3B10EE81BCA340CFBC870790BD8FF802BEE4FA70BC91B8923D28E378BCF2F5E4BDC49EB9BD84BD823D32298CBC6F70AD3DC2C916BDACEED83D5B16D6BC4D1F3B3D94C1903D74536C3DDD12063D7B7537BDC551983B2890F3BA47652E3EA063C7BD330F80BD20B7AC3D9BBE9B3D0B6CC6BD35F08A3D9F37D9BB69B58DBDFA8EA6BD17FDDD8A8080A53D5C553A3D748569BBEA88013E238C583EDA84133D13ABA63D1FC10D3D2266C23C23DFFCBCB25FEA3DCD5F43BD9D68D53D442960BDBC0D713DF5DDFA3D73201ABD6A9C3D3E8621893D7691003D077B77BD2000F53D40FE173860FF653DCE403CBD2B7B873C6A54A73DA29CC63C7F03D8BCF42CC53DB1D3433D723A1BBE26C50BBE1207C23D536EBC3C0CB231BEE92F2D3E540D38BCC840D3BD0D27103EA5A48CBD68C4A53D469C78BDD2DA3D3D08F777BD4B06D7BDDA9F5DBDFEF6E0BD9F6AC1BCA6AC73BCDBAC523E2C35933D65CF30BD50A19B3C88EC123CF2BFDC3DE56F0B3BB9E7E53C2C3489BD426A65BD918411BE7DF3283DE3EE483DFFA1AEBD64A00B3E94E0953DCA3AACBB2455C53C52BEA63CC2AC34BE4EFC37BD328105BE0121C03D0CE7E3BCEE00F9BC4D5E07BECDD5E4BD48A19A3DD314043EDEC2D1BC0FF5C2BCD2C0CCBD74547ABC7809E43D80C769BCF7609B3DF60217BD387E783DE682C63DBDE5A73DE642D93DC851ED3DE054AF3D78EB383EC08DFA3D6A67D9B3CFD10B3EFE2471BE167E80BDF50740BDC018173E3196C1BC544579BD30C7B0BC3F6152BDFE3E0D3E97F2AA3DCBC70F3E0D8393BE584B4C3D76A57ABDF0474DBC44A12FBD341B9F3EA8F0ACBC86AF95BD1E5EED3CAE5B583DE811583D72DDB63B3BADC5BCF93D443C30B58D3C3B56C73DF20E89BD01C75FBD0A44923C0644C03D474068BDB32BACBD6FA9093B1AEA1ABDA54A06BD9D3C123D107109BEA61F1A3D26EE7D3D2E20C8BDE03CA5B9B0AE8ABB469BCEBCBA58DCBD7AC4983C9DC94EBD3C624EBC08CE86BD415507BED6A15ABB08D4A23DAEE1E0BC3EDD85BD4FB261BD545353BC60E158BD2557993C18C353BCC381173EC2ECBDBA20A405BD4D8D23BD,'2026-12-03 06:59:03'),
(54,'Tên: Hộp Quà Tình Yêu Nama Truffle Box. Danh mục: Hộp Quà & Combo Sức Khỏe. Thương hiệu: PureChoc Artisans. Giá từ: 550000.00 VND. Nhãn dinh dưỡng: Gluten-Free, Vegan. Dị ứng: TREE_NUT. Thành phần: Nama socola dừa, Nama matcha, Truffle óc chó kèm thiệp lụa. Mô tả: Hộp Quà Tình Yêu Nama Truffle Box được chế biến thủ công từ nguyên liệu tuyển chọn, phù hợp xu hướng ăn uống lành mạnh tại The Sweet Lab.. Calories: 510,0 kcal, Sugar: 13,0g, Protein: 7,0g, Carb: 31,0g, Fiber: 6,8g, Fat: 38,0g','0297a72d3a346d2f2be7977a8c6aadf65f1954624598b948adad8958b452832c',0xB9CCE3BD10A9B93CBA971BBD105E74BBC52522BE66B6853D9EF5273E148C1C3CCA9C8BBCA0E9DBB932437A3E7FA906BE49A431BE1AE5F0BD5A1015BD12B721BC8564473D1D64BD3D9E430DBE71722EBEFA8DF6BCED4077BCF8913DBC3015953D17040EBD2C6098BD90A43ABD3A74D83D2C35ECBA5B574ABECCA2EE3C6FBDA73E6F9F463D33B89C3CB8FFB53D24B1B8BD3204BCBDA32E07BE9878AA3D6664903B6022ADBDDC8E65BD5E0057BD501A34BE377F243DB602FF3C2B749ABD6FD5823D0A9BCB3C9386493D854839BD301E0A3E995BB9BDB73B673DB919E1BDE3A354BDFD8E84BD16A6933DE0628F3CDDECD83D2C159FBD38F39B3D09B247BE267D123B3470C73D81D311BE53360DBE481D2E3A2589F0BD8FA5183D4FA5883DB15DE6BD344A0BBC4A46E13D382179BDE0FD9B3D6CE0CD3C68F60DBD2AB3A93C968D383D3ED394BDB45DB43D2C883D3D2AF466BD54681DBE4110E83DA6300FBEBA564F3E1180EF3C07E3F7BDFE17D7BB42E0783D02A1D43C6D3EAB3C7F4F0BBDD21D23BBA1594EBDE7331ABDC0469ABD0A99903C89B7443DDCFF84BD5DA9CA3D38B3C1BDD9D97CBE64940FBC164B1E3D2ADD44BBAEFD373E9F298A3DBDDD31BEE9618F3C45D365BD41F02ABEE5B795BDE0408C3DD9A0B73D28A488BD32B918BDAE9431BDD123A73C8AEE09BE1140D73DBCEE61BD4C2B53BE620514BE1A08573E84E30A0BBFC3903D43FDA8BCC425853D6B6939BBF7E8523E445ECD3C8A1D28BEFB200EBEEB5CB6BD26D6743D408974BED84152BDA62618BE40BF1ABD72E871BC9C6C5ABDF606B3BDFBD316BEBB9BBE3DB41735BDC066FBBD9820403B7D87BFBCE445313EFAF9943C674E833D62D46E3BE4D599BC2A8B45BC91587A3DBCAC5C3E567619BDFAE94BBDB651E3BD45FB17BE384E97BBE28B66BDF34818BC84FCB2BD9E22E43DE2D09D3D1422A8BD5816083E4619903DF67B20BB9B9B44BD46832D3DAC9C08BDE712163E4A65943D67690ABEDF598E3D9DA134BE1CA1733DDE2F113EC9BCE8BD42124A3DAC504D3D5D88C63D365C073EAB66B23D6A99343DBF16F5BDE606A6BDFF8207BE5EEEA3BD9A4ACCBD55C2EFBC9A28BA3D4E304B3DDE1006BD4EA1D0BD8D0A433D2BF5B03D6F15D23D9C36EABCD020CA3DEE49173DC431E23D15C864BCE55E133D9844D33C443982BC3045AAB9A8EA3E3B36E26D3D1AB3B4BD26269DBD18DB503DB2250A3DE183CABD3EACA03DDCE8A23DA9C839BD13E322BD5A12088B947B2F3D0662063D8DDA0CBD4EF8373EB9F9373E892C393C784B513D4C457EBDF721443E5EB7F93C822B66BDEE8617BD32D1BD3DF4ADD33CC1448E3DFB240A3E02B68B3B6639A03D08D800BD4C6BB03CF0EBCCBCC1C2583DFE2612BDDE2DD8BBEEFF27BE943033BD0C8B0E3EF6C1CC3C9FA5A43DF4FCD23D02EF543D02DA7BBE140BEEBD06564C3E9BFEA8BC119EDCBD193C8C3E4912823D9328F5BD92B28E3D3CF164BD7C3A6BBC1D13A7BDDE3F7D3CBE58C9BD76810CBE8BE18BBD34C10FBE7B831ABE3A93A4BC5B9F8F3E6BB8CE3D0C84343C624BEBBC3EFEB03C4BA3A03DD8273DBBE15EAEBC3BF322BEDD0F90BDEED9203D362AD03D9C9C27BD790219BE5762573E2F20403CE36DCABB7020183D27EF2B3D73E440BEC4AA42BD4A736FBE517C9FBCD845453B178D17BD5417CEBD3EE1A2BD7C02113E4AA4853EB5B0913D08BA74BD52005CBD5A6D183D0412BE3C6BE3083EEFDC2C3D49C4D0BDC713AA3D9D43843E921C1C3E7DE6033DD12CFE3DEBC1203EED67DD3D2BCD863D7AC2D9B328E6023D6D3D89BE3D1880BD2CF8613D9845DB3D86C14B3C4206CA3C8090143C5A0AF6BCCB09043EE0AA4F3CE6B50B3EEE66AFBEC178DF3DA6C3983C13E8043ED7A807BE62E04A3E364D4B3D892AC7BD5FB8883DE134183EB2E7F93CBE3B94BCD7FA4BBE32230BBCE023ABBCDDF18F3DF3EF98BDDEBB6F3DA6DC85BA961B1F3DBD77EDBD7DF259BE358F15BE9BA995BD5BE0D3BDA7ADBF3C831417BE7C1AC93D7012A93D9270C1BC0837403D47EA47BD30F169BDACAF79BD749203BD0E4651BD4005C2BC80E1E9395B1B90BD0384CA3B6C54A33D8C4F6D3DCEF643BD3664D5BC1B053E3D936422BEF18BE73DD84EADBBA1C7093DCADED13D3ABA37BDB3B682BD,'2026-12-03 06:59:03'),
(55,'Tên: Combo Gia Đình – Kẹo Dẻo Trái Cây 4 Vị. Danh mục: Hộp Quà & Combo Sức Khỏe. Thương hiệu: BerryZen. Giá từ: 251000.00 VND. Nhãn dinh dưỡng: Gluten-Free, Organic, Vegan. Dị ứng: Không. Thành phần: Dâu tây, việt quất, cam chanh dây, xoài hạt chia. Mô tả: Combo Gia Đình – Kẹo Dẻo Trái Cây 4 Vị được chế biến thủ công từ nguyên liệu tuyển chọn, phù hợp xu hướng ăn uống lành mạnh tại The Sweet Lab.. Calories: 277,0 kcal, Sugar: 23,0g, Protein: 0,6g, Carb: 66,0g, Fiber: 4,5g, Fat: 0,3g','4b3a242b9fde197d04112c21ca91cb1f569c8a3aa38920ce9fb717574b4cd309',0xF0E015BE089A303CD36F0FBD39E229BD79ABCDBD6A5FBC3D284A5E3E4FF7FA3DBFA20A3CBD0A75BDAB328B3EB0FC3BBEE73F0FBECB2B9DBCB6EEE5BC668D413C36430D3D0C22803D4A2637BE53861BBEE25189BD404760BDC5F1C8BCB9B0863D97A3193D60F3BFBD1E6925BCE854B93DE893AABC40CB2BBE7A5700BD6E6A933E616B7C3D971E62BD7E45883D2806C7BD7B9D77BD5D0226BE1ABA963D145DAA3C43996EBDA5866CBD9277123DC59550BE0C947D3DBBA52A3D647A8BBD0742E33D9651AC3D47534FBD183300BDC982AD3DEF0FD5BC41000B3E657FBE3C7A73C63C7A9940BEA6308D3D0E3C5FBD96372D3D7FF2AA3C378F963DE9EE18BE2CB1DBBC2207A3BCD90A1CBDC358E8BBE3546CBDC43EAFBD03F026BD99630C3D6223C9BD2620323C63102B3C70D522BD556AEE3D8D73133D186F95BD706783BA01BAEEBD64E1E73ACF3EBE3D2020EE3D5DF976BD626BE1BB2C36CA3DB04AC0BDEE2BC93D7C66823C7263A5BD6085F6B918703F3C6C4C033DE8892CBDD6C55ABDFC90183D9A9AA33CE9B735BD6CD980BC56C56F3D8579803DB78902BC69DCF43CD26518BD8E8215BE055CA6BC9999B93D67E227BCA651BB3DB946263BDACEB1BD611166BC3B73793C850B30BE5566E3BDBE80B33DCE6CAE3DC16529BDCBFA043D505A2C3C7A6E0EBD52CE35BD22FFFC3C4891163C3E8014BE1E3AB0BB34F1353EFA4A070B8248783D78A9783ADE6BC93D8EB310BDDC3FF93DF21232BD343D2DBE7DDBD4BD7DFD9DBD7205ABBD5A2247BE84C4B1BD7D9BD2BD9071893DBCC7073D016E793C0E718D3CA0D7F5BDA02F653D0156A03CA4FD4ABDED14B83CF8225DBDCE0AAE3DF27E6C3DE705AE3DEDE63CBD786880BD9FCAAABB852E123DB414D93D8622833ADA3CA3BD0CE455BD828221BEEF1FC63CD7B5C2BD227C7F3CB0F899BD321B923DAE4F0A3EAF8E0CBDA035643CBCB0783DA09301BD580BE5BC70ADDA3D00C4E5BC0FCA203ED4A2BE3C4F3E05BEBAAB9ABC9C4051BEFB163E3D6B568D3D094A75BDA6252C3D9C579E3B78EA853D7C4FDD3DA28BCF3C663E66BC41C39CBD238299BC2EB54ABD699544BD90AB78BDBC0460BDB0214F3D7525253D08D589BD466514BEAFDC113E4C9E1C3C7F5EEE3D298685BD285BBC3D2DB78BBDD6B68D3DB7CA953D9F98213DA7596C3D4FE9693CD4E2583DB627E0BBDD21EF3D5DD38CBDBE4689BC8C72103E9CE0C23D7ECDBDBD6DA6813D6099BB3D709BAFBD5BF7BDBD28BFF18AE1C05B3D32DBC83DF60E9CBD704CAA3DA85BD63D5A8F6C3C6320D83C8056343DB11C373E226F16BDBF049E3DF5050DBD3868AE3D1E84D1BC1A340E3D21055D3EAAFE3DBD5979A23DCD4F683CA3D9E63CAA68DABC4CAA043C61588A3DB65C113C407F9DBB6C4C843CA5FC0B3E50A18D3D05D19A3D9DB1B43DA9144FBB74365FBE34121ABE34370F3EF07D3E3AD0F3B3BDFE56FB3D5C82613D26DCD5BD564AD53DF69F98BDFF6A25BC8822ABBC0065AE3D1C59A0BD98428DBD23630BBDD74743BD94169FBDF1CE05BDC35B613E32B1813C61CC8FBD55CC473D544C53BCF66A893D9C46443D08C7133C6A7104BE067221BD920A0FBDC3C7293D7D59B93CE0CDECBDB8E7053E2CB27A3D3FE357BD3CF646BC6E60913C0CFBEABDDEE78CBD482E86BE45AE3E3D9CDB96BDC06862BD30B392BD8D4121BEA234ED3D3C114C3EB2A6C73C79C306BE2622A7BDD6B437BDC0A7513D198A0BBD84B37C3D7835D1BD40D61C3E5FA74F3EBF06FA3D9422123DD00A073E03220D3E88AE123E99BED53DA333D9B3C2963F3EDAE4A3BEA0F197BD221E053BD75B0A3EE5CD1ABDA3AC2BBDB84189BC5B64543DFDF9CD3D24B2203D5266F83D905E83BE12129C3CD0E677BC87D7473D0D82E0BD18581D3E2D6A0D3C14CA0BBE7602143D90497C3C58A9BFBC6A3805BE032989BD6C16023DE150BCBC3EA6E73DE421C2BD663D0E3D5A79FB3D4CA9043DBCF91ABE64D127BED6C24FBD52515FBDDB2ACBBDFF8D39BC1611E5BD5B373D3CFBD48B3DD82A7ABDB7921FBC1217B83C71722DBD0366AFBDDD97033D99EFB6BDE4AE853D03D852BCD86714BE60D741BC265FEC3DCEF75B3D99D8AABD6CC8373C9113DA3D0333DFBD4F52743D2953C5BC73FCD4BCA84D35BBE23486BD3ABDCFBC,'2026-12-03 06:59:03'),
(56,'Tên: Hộp Quà Doanh Nghiệp Signature VIP. Danh mục: Hộp Quà & Combo Sức Khỏe. Thương hiệu: Sweetie Present. Giá từ: 756000.00 VND. Nhãn dinh dưỡng: Gluten-Free, High-Fiber. Dị ứng: TREE_NUT, EGG. Thành phần: Socola 85%, bánh ngói hạnh nhân, hạt dinh dưỡng, thiệp thiết kế. Mô tả: Hộp Quà Doanh Nghiệp Signature VIP được chế biến thủ công từ nguyên liệu tuyển chọn, phù hợp xu hướng ăn uống lành mạnh tại The Sweet Lab.. Calories: 490,0 kcal, Sugar: 10,0g, Protein: 11,0g, Carb: 32,0g, Fiber: 9,0g, Fat: 34,0g','a20ecc4e58650067cb91ec4d0e7f251ff2c9e6f6d7ba77181decb2eddd4c8e91',0xB32933BEDCAB9B3DF9D9D13CF4AF55BD953AC5BD4588193D0E21863E4BEBAB3D2374803D216575BCD0867F3E85CC12BE5282EEBDED73A3BD86A6523DDD70D6BCA025913D98D9AD3D9E2D34BE4FE430BED1D5C7BD9465163D7958BD3C10A3993CD5717B3CC47BCBBD85FD69BD88EFB73D0B62023D969BF5BD6781303DE423683E3FDBEE3C8774503D355BA53D5E0548BD7A5433BD26341EBE482BEC3C746604BCF9B78E3DEC23DDBD0197DFBD3AB446BE675AAA3CDDA3833D4D9606BE729DB93DB7E9A8BCEC12623DA70AB0BD1DF82E3DAF0FA0BDFC6C1C3E2B2E183DC58E64BD335EE3BDC6A7DA3CB64305BCB3333ABC13E6C8BD870F073E683921BEE67D5EBD06CE0C3D3086B1BD2D30D4BDBCA6AEBC18FD5BBCBA83203B6C7EB73DDA50A7BD20ADDD395BCA8A3B852CAFBDBE41DA3CF06403396B5406BD78BFE43C2267BBBD3A1507BD32B3523CA9DEE43D627AA8BD1FA800BE8025873D2D3130BEAFECF93D79D705BD9B1F0FBE5680EFBCEC09D43C4703273DE01842BDE7F0A2BC2F81893C1996DFBC9BFCD3BD83E68ABD0097153EB5434F3C4311523D9571B23DB4712ABDA61A6EBEAE621CBDA228DF3D968CE3BC78DA333E9F57A73C206C0EBEFD33DF3C0814133D5BEE1BBEDDE5BBBD8406F03CDC2B6E3C8492DDBC6E10183D17F4D8BD80D9ABBCEB1ECFBD5CBF583CDC48E1BCCE182EBEB62722BEFF9FD73D5843000B1663AD3D4272FA3D9A93983DB05B12BDA4C1983DC85C2E3D8F0304BE805D16BE3F382ABD80D694BC5F6026BE525FDABD1EC40FBE8CFC1D3D300B4FBCC80C2CBC043C21BD12A6C6BDE5FEBC3D90ABD93CF5D124BDF8D4E7BC670C38BC07FCE33DDC761D3D61379EBC5C396DBDE69750BDF36382BD4D3C103DB2F0243EA41186BA77CE183CB552D1BDDC5E3BBE28A1263D8612EEBD31FC34BC228A7CBDD43F983C9D5FBB3D3A2281BD6FDB133D2B42AE3D5402BBBDFE7C483C5B5F833DAC2CA7BC135F623E9853AD3C863B13BEECD703BB51F249BED5B7E13C94678ABCB26099BDE2A5333D7315133CA9BF073C0AEC7C3DDA638C3D6AF080BBAA8A23BD0DC4FBBD663D30BD030ED6BDF874CCBDB0F0943B400BDB3DCA6FEC3DC1D13DBDCCF806BD59F7623D5C32E13B38AE2C3D243589BD9AA1073EE761643D35F21C3E5A792C3CB5CCD33C5A0F4D3D052096BBEE53D33DDAFB1E3D5286473CC08D34BD55D5ACBD8D0B073DF04EF73D522E30BDE659ED3DBBFA033DDC4F133CB2E3A9BDFA48F28AE94B6B3D0FBAAE3D9C5BCABD4FBA133EB00FFE3D80416839BA39E63D28181B3DE28EF43D74E95E3D1482C03DD23203BDD895AA3DF95493BD7A21053D53C3C13D4C05C13C5A01543ECA42F53D6099B43CB2E98FBD09071A3DD3A8BABC28E9743D9B8E7ABD5C57BA3C39A9373E60B90B3A411FBABD8EDC903D483BB13D46D724BE643F42BEB4AE703D29DF923D760653BE953F323E91B9A43DA2DADEBDAC4C193D366251BDCC772E3D82C5E6BCCD6DA53DB44193BD70DE26BDAA9D893C1839C1BD61DCF9BD525F0EBD8858743EC5DC463DB0BBEC3B5AD5493DBA9245BCF5541C3EEDB4E93CD9835B3D6417D5BD8D69A8BDBA36EE3B3FE9A03D6AE35CBD8A39BCBDB6E22E3E1C9155BCBCA84E3DE55682BDC031763D6ACEFCBD8EBA81BD227775BEC4FB723C28CBB4BCDE1DD7BDF7FBB4BD287D0FBD7D37C83D321E633E4552FBBC52D977BC67EB88BD03DDB5BDAD6C0DBD4E9D623DE26F3C3D592BE9BC0B66F23DCB44E03D76E1B83D3B1607BD6EE04A3E8CECCB3D808F643D8F0C2F3D0657DAB368AADA3CECEB7DBEC431F0BD5A7F11BDB2ADDA3D6BBBA03B962088BBA12671BD105670BBEF4FB93D1AFECC3C17ABB03DE1A5A2BE02EC7FBDAE8603BC0B571EBD28DF0BBDC6FA803E883815BD75DFD1BD085A443D6541FE3DAC2E53BC40AABDBDB23708BEDC257A3C267CCB3D528FD13DD32756BDC3B9EEBC408D9A3D4C005A3DE51F76BD365B53BE679F53BDA491E7BCB2438ABD33EB86BCA642C7BC46D0ED3C8C16F53D5C8B79BC73DD963D49DADBBCF25254BD7A9A66BD1E2B463D689FE7BC3A0A943B1EE1323DF011B6BD03F8C5BD9499B73D9E6D8E3CF874D5BD8696B7BDECEC9E3D8ECD0FBD6B91C63D582F0CBC1C6E433EA85ADD3B680D9DBD14E39BBB,'2026-12-03 06:59:03'),
(57,'Tên: Combo Dành Cho Người Tiểu Đường. Danh mục: Hộp Quà & Combo Sức Khỏe. Thương hiệu: KetoFlora. Giá từ: 336000.00 VND. Nhãn dinh dưỡng: Gluten-Free, Sugar-Free, Vegan, High-Fiber, Keto. Dị ứng: Không. Thành phần: Socola Keto 75%, kẹo dẻo không đường, bánh quy dừa Keto. Mô tả: Combo Dành Cho Người Tiểu Đường được chế biến thủ công từ nguyên liệu tuyển chọn, phù hợp xu hướng ăn uống lành mạnh tại The Sweet Lab.. Calories: 390,0 kcal, Sugar: 1,5g, Protein: 5,6g, Carb: 23,0g, Fiber: 15,0g, Fat: 29,0g','0bb73c4e39ea8bfe9408c35255589f9f3aa94b0695c2bda4d969ea292532bfd2',0x89A90CBEA56C55BCBFB7533D8071F8BCBDF244BE9297B23D7D8D7A3E58D9ED3D6461E7BC7E516DBD2E65893EE0CF47BE499143BE449308BEC6D38ABCA663A3BCD76CB03DE130213EB10057BE943135BE2C81A5BC0A60DDBDA6128D3D99B0223DA96E6A3D60562DBD8F57A33C9F61B13D28622FBDBC3481BEC2F588BC3BDA623E0179163D4A8090BD7612923D789C0CBE07DF48BDF0B52EBE6AF1D33C445FCBBC1FAE51BD9A4221BE10C9C53CA45E77BEFCA2FD3D5BADB13D838925BE5A71DD3D7E5FC23D3CD2AFBD541AF4BD363B27BA28A324BD369BF53DDEEBE43D19B4C4BC6A5E21BE37FC5E3D8AEFAA3CD27FF4BB2771B2BB2D1D833DBB373CBE0C42383B5934893CC3A0B6BD50BFE0BA78DFB0BD2DCC05BE4253773D8A2EA43D8AFC1CBE9F915C3DAB4A4E3CFC6B74BD00DEF03D2645C73B105727BD558C593DB7818EBDCF5E703D6668093E4E6CC03DE01278BD7658B33BF30B4E3DCF9F4ABD44F4AA3D5C96593C41CC09BE835039BD96FB33BCBB24A63BEE28BFBC2D2702BED84B5BBDF0819D3C54C42DBD304FD4BDA0529F3DCA41DB3D181EB03CC1A2DF3D2CA6A0BDEDFC50BE0DD647BD4E4C243D97BE58BC032E3E3E1A3F263D199F08BE8AC4FD3A0EE63BBD37E951BED9FE02BEFD82013D68CD8D3DCC60BABD7D4FFD3D2D83523D5BE4BFBDF18184BDC6F0713D8A9BF1BB97BF28BEE8D5F7BDAD24093EF893F50AEC55D03DE2B1B0BDB1E0A83DB31F81BDE798133EDE6FE8BD54D67DBEABE249BED1538CBDFCDABABDA6D333BE8F2CEDBCD066F2BD7452013E1228933DE8F91BBDB3BF943C5BF6ACBD2ABE043E62FFAE3AD1BD8CBDFA5A303DDC2C8ABD05EA3D3D6632323DAE4E4CBD723DB3BD9DE926BDB21576BD014BB63DB8FADD3DBC2426BB3E7000BD88067FBD965F96BEE6CF413C8CDA9FBDFDA504BC0236B6BD2F58213D918E0E3E7205ACBDA1A1F83BACFA5D3D1480F5BCE02938BC8333D83DB5D562BC64035E3E4A2EAF3D8B7C1EBEECA0AFBD564C24BE5233C53DCE689B3DAD6613BD5F2CD4BB297BB73C7725AF3D9BD7FD3D70EE31BDB32A953D6EA1B5BC74FD78BDA8545DBDB06D94BD2D8ECABDF10683BC1C137D3DEA168E3B724CD7BD27EF07BE17131C3E9B7FCF3CDB8F553D6A8251BD8748FE3D91ED2CBCB94C5FBC4C86C73D8A161A3E9A507DBCF834ABBCB61EB5BB9EDC0B3D7E070F3E1F69F7BD1C02A2BD9003C33DCE80CA3DE447F7BD5445663DC0ACE13DCDB85ABD2B77CBBDA6A4E88A5F5CC83D2035113E3EA7EDBBD5D2153E4A6F1B3EE6A7953D45F7383DCA8014BC1E22273E0EAAABBC5CEF43BB686953BDBAF8303E217AA8BDB5900B3D9C50023E9941A6BDAFAB1C3E6D40643C9A08923DB0F198BDEE30253D6ADCC6BC3BDCC93DB871093A8ED3A13DD1E4A63D3359923D3379913C8B160E3DC5BA4C3DC2D94EBE1CF93DBE8A70D93DA616A53CD6983EBEAE11193ED257243D80F7F7BDA21FC83DE6CBCABD5D7ED53DAB6A683CA23DB43CEA52BEBB6825DCBD72170F3DA9AF1DBEC59A8CBCFEBEA9BD5A985B3E326A823D7138AEBD78978C3DEF59B3BC7EE5F53D5A26393D5E948C3C706104BE175B8BBD826D59BD612A053D073ED33D0D6F08BE7730433E0F81753D49EC55BD0B94C7BC0D94183C974C4FBDC9429DBDF4AC1EBE97D0EB3D01B145BC6E68DEBC11D5A7BD1ADABCBD7F311D3E0D8F493EF1385D3DFB8E9CBC4841B4BD57EB71BD36F6063D3AEA68BD3748A53D7C2BC8BDB3CE8C3D4574623E46A3C43DC5BA903D6937103E9E0ED23D44EF693E9BF5093E0F3CD8B31A8F833E68B7B4BE1D02D8BD8A886E3D213E403EE27C55BDA2CFAFBCE62E92BD0CDAB3BA42394E3D1EDB0C3D235B843EF05C94BE4BF7753DA23745BDB67BC73C333D6DBD5D61633E32F5133DD839A0BD7C508F3DC224973B7A57983D14F78DBD155343BD01185A3DEC8E2C3D9A430D3E7AF6E3BD9087633DF8E4083DDA66683C44C12FBE276DF6BDAA0A18BD9781A8BDAC93D5BD00CF803D5EE613BE66B2CD3D4642E13D0652E7BDF284B03DBE8B0B3DAE9A22BDDE166FBD24F6143D6E698CBDBC65443C9B868CBC2B2C3EBEC8CFA73C583B523D2C0F033DF0D126BD30ACC93C5E90CB3D4E48A8BDCF17273B444BD4BCD6E7BC3DF47B643DD07D3FBDFF0AA63C,'2026-12-03 06:59:03'),
(58,'Tên: Set Quà Sức Khỏe Mẹ & Bé Yêu. Danh mục: Hộp Quà & Combo Sức Khỏe. Thương hiệu: The Sweet Lab Signature. Giá từ: 201000.00 VND. Nhãn dinh dưỡng: Organic, High-Fiber. Dị ứng: GLUTEN, EGG. Thành phần: Kẹo dẻo hữu cơ, bánh quy yến mạch, bánh muffin chuối. Mô tả: Set Quà Sức Khỏe Mẹ & Bé Yêu được chế biến thủ công từ nguyên liệu tuyển chọn, phù hợp xu hướng ăn uống lành mạnh tại The Sweet Lab.. Calories: 340,0 kcal, Sugar: 14,0g, Protein: 7,0g, Carb: 52,0g, Fiber: 6,5g, Fat: 10,5g','a1a58c13f79677a48a60a33d7600c73f7c4f210093e286566faa622c71a45b55',0x3A9514BEDEE5433D87EF893DCE484BBD24ADB2BDDA088F3D508B6A3EDAD6993DED01173D4FAD0B3D5192823EEB3119BEB337C4BD7B7FF5BD190F10BD5A9B203B8C30473D4092A9BC0FF5E1BDB84BE4BDC657D0BC933D1ABCFA2FB63DF7A9153EBC5686BD60317ABAD29602BD1E09EA3D80F747BA245CEABD8C274DBD48E73F3E36CFC23DB14642BD2AFD053E21D286BD1C57E2BCD1FB24BEC2572C3DD523873D903988BDE18B2DBE98183BBD5A1737BE3269103D0C22AC3DBB0C77BD52B54A3D9A584F3D137DA4BBA4AE16BD16121B3D7639E4BDDCF6BC3DE9D4DCBCF820E83C5D9CF3BDF208813DDD4A403D3C358EBCC52DF9BD2652943D86B82FBEE5E5B53CD8C93E3D1622A9BD265A67BD2CE05CBC2DFEE4BD06D0FC3D036E133ECADB09BE946715BB78B19A3D75889CBDFD6D723D28C70D3D17786DBD5E7F3FBD33EFA0BD8DCB88BDE4DE4B3DAF2D633D2A1F53BE9F14E4BD9240DC3C4C8E5CBD78436A3D8CD35F3D28FD3CBE2E6233BCDC5488BD66BE453D71A310BD5ED9BABDC549E23C4343D2BB880B0EBDDB0E8BBC53F4A23D5E36D83D108E9D3D99016C3DBFD002BE0EDD33BE043F17BB7E51C93DB161BFBC8292E83DC0B0DDBB86819ABD72AD24BD5ACF25BD6EE40DBE56D53D3DD917483C2696123E34233EBD84A08EBD99DD1EBDD0E0B7BCB2EE38BE5240B5BC87AE14BD9E2058BE3865F5BDA831DF3D50C1ED0A005F1E3EFED217BD6023083D4E4BC0BCBEC02D3E2E8A4FBD9C62B9BD4F8585BC3B4A51BE660AE83C34FB88BDFE98ABBD535DF4BD3685083D1FF8AABDB6D7383D4DE8F1BB03F500BEB53D9F3D76EBCE3CDFF295BDAAD2D83C62A7203D5A309F3BCA1D9C3D5B21D3BCA53D1FBEE19195BD8E8186BC55027C3C28D5223ECB7DA63D3E0ABFBC1FD0BFBDF1305CBE58604D3BEDA8FFBDAE89433DADA9EBBC4BCD5B3D7C21133EEF233DBDADD9973D675D333D003A8F3CB2BED43D7234BCBBF4C5D03DDDF23B3E844911BDF0450BBE58F42ABD295282BE22F6523D902BD23DB0DAD3BD027CDB3DD4D904BDC263AA3BB00C2EBC8C1FA23D73C8DDBC4DDBB8BD418A0A3D382109BEEA9216BE28CFA0BD8A287B3DF4AE183EE3A8A73D7E9E24BE24511CBE998627BDB2661F3CF256C03D67AD9FBDF05E773D7D2354BD58B0993D1064A43D7F65E73CE374883DA018C1BD4AEB1B3E428A5D3CF5FEEE3DA47861BBB279A0BDCCA6143DBD74CC3D12F138BE2BD3EC3CA9A3363E5A1887BDA01D41BED49BED8A0682C93DCA34EB3CA0D4BFBD9A9C623E50B81D3EA94B3C3C1AA8EA3DC46ADF3CD5450F3E72B8CABCFE40D43DD20EA3BDF8E7CD3C7EF415BDA2E42B3D24ABB63D40E8993B403D1F3E14D40B3DFD0C803CABCA4ABDC06A1B3A3D63943C34FC073D72F603BD655ADA3CCE66203E3AB7453D863C5E3CEDE0F33D5C39BEBD221040BE041E58BE2403F43D82A1A13C690A10BE77333B3E0D132ABDA86B63BEC23AA93DF06BF7BC8155953D50B0BDBDF390BF3D14362BBDA3E7A0BD0287DABCA53A05BDC7C707BEFE928A3CE18D5B3EBC2BB3BDC107B4BCA6278A3D1F43A0BDE03EAC3D0A1C733CE782ABBC98144EBDCCA87FBD084397BDF5FE813D47F922BDCAD619BEDC86CB3DABD6FE3CD1C1DD3D59B1953D36568D3D429229BE7F7012BE8E1293BE919E963D0A7080BD37DF00BEC8BE1EBE22A5D7BD3BC5C93C53DC303ED945963DAE470EBD37E5C0BDCC4F2DBDB193E43DE9C7EB3D52BB3F3EE9FA8FBD15B5303D9C7D2D3E2741C93D5527703DD9DE2B3E4469193E33D6DD3DD2EAAA3BDDFCD8B3E719B13DA62B60BEEA639DBD9E5B5CBD65E3373E7999EBBCCBF885BDE0518DBDE99FBABD1CB8183E8299283D1A920F3E2CE83EBEDFAE4B3DCD30AEBA32EB953DEC33993BDC955A3EDC9E403CE6C12FBE8B150DBC90A39C3DFCF5AF3D93C980BDAA2AD3BD72899D3DD5E095BB8D4CF33DFA7DBFBD0F0EBC3BB2C5A53D1870B5BA1237693C5A2D64BD907B333D12F4C1BDC20DC7BC22886CBC65369EBD86DD903DB797D13D52B6143D2A2284BD92E5263DEEDF06BDF62BCBBDEEDA0C3DAACC233D566AE8BCBFECC43C9AA4CDBD31E428BDEB14A83D4DCF123D37AA32BCF04DD5BCDAAF9D3DF2E4D8BDAEFCDB3CC2665A3BC085203EB297113EBF8D9EBDB6D6E2BD,'2026-12-03 06:59:03'),
(59,'Tên: Combo Detox & Thanh Lọc Cơ Thể. Danh mục: Hộp Quà & Combo Sức Khỏe. Thương hiệu: BerryZen. Giá từ: 154000.00 VND. Nhãn dinh dưỡng: Gluten-Free, Sugar-Free, Vegan, High-Fiber. Dị ứng: Không. Thành phần: Kẹo dẻo táo xanh cần tây, kẹo dẻo atiso đỏ, trà thảo mộc. Mô tả: Combo Detox & Thanh Lọc Cơ Thể được chế biến thủ công từ nguyên liệu tuyển chọn, phù hợp xu hướng ăn uống lành mạnh tại The Sweet Lab.. Calories: 178,0 kcal, Sugar: 3,5g, Protein: 0,5g, Carb: 41,0g, Fiber: 13,0g, Fat: 0,2g','8ed276ca962606ada52f0830621c3c2d803909500f4554f109b1a454da7e145c',0xAA1842BE5D07A2BDCE83FFBC0E8D213DB8450FBBD4428E3C9E05363E85D0313D7EC3F4BB7FE089BD3EAA8E3EA5811ABD7076EDBD825BEEBD3FE0AABDA42CA6BB5D31D13DF0FA653D87A5CDBDCB6EAEBC908185BD3CE80EBDDAD13E3D9CD4DC3D98DDAF3DCF768BBD4CDD71BCE3F48B3D8B5882BBF4F53BBECA83D33C1A38813EDF173B3DA2DBCDBDEB9B253D6ED5853C80E68FBD68F8E8BD91EB3B3DDE09673CA0C1CBBD503ED2BDBAF428BDDB5B1FBE2A631E3CBD79B33C3E912DBEBC1637BDA79F803DA5D0AF3B874590BBFA1ACB3C88605DBDDA8A963DEE6E163D543762BD06C73CBE54D64A3DA04281BDE8AEE63D601C82BD39558F3D1CB4DDBDD22C953CF278083E648046BDF853A93DDFF716BCB63FC3BD22FB09BEF87EAEBCDDA14EBE88871B3D6C01C3BA8B0BFBBDEA0BAB3D9CDE9C3DFBBAA4BC89E59ABD9CB5813CB42C073DFF70373E5380053EE03CF4BA294B9DBD3FEC583D3AA52FBE66CE8F3D66D9083D30490DBE50B9343D68646C3D4474693DAD5030BD02CE273C5EACA0BCFDDC923D3A70013D789492BD22D0BD3C4DC38C3C5218E83DAEFBFB3CF16218BE900DE5BDC19EC2BC782DDB3C9B29F0BC2EE93C3E22F7033C8E0B5BBD2841C03D0DD668BDD7AEADBDF452AEBDE2414C3DA833E03DDD416DBDF4DE4A3CDF451ABDEEBCDABD43D483BDFC57943DA0B8A4BCA9D277BDFFAE5BBD12705D3E0CE2C70AB67E5B3DCB5DC9BC8E72C93D3014B03D0AD6593D91EC2DBD313228BE801EFFBDF7902F3D7455CBBCBBC81EBE7E9186BD998C21BE7918CB3CCD56F83B78DDBABD521595BC4B4D35BE1BD3DC3DC93050BD96D26BBD5B371A3D31FCE9BC731DAC3B10C5233D265B043D00C2DFBD208995BC8EB0113C7656023DC1B1CA3D4CBCA93C64277EBD7A8A8ABD24BF55BE0A7F933C92C710BEE4DF4A3DA817FABD5252BF3C9E7ABC3D9F4E4E3D80F491BC91EF0F3D62B4753DB0D98FBD15D1693C8FE6003D185E103E6D1D783D7D2420BEAE834CBDA5524BBE6AED933C6C3C25BC69B7CCBD98AA363C96AF03BDBAE2643D342E4C3E5C9F423CB622A23DD14297BD6C858A3A149F70BDC82DA3BD2ECB4CBE00A0413C4CB2AB3C3B97663D3470C6BDC5C109BD0634B43D5E5D383DA452603DCBDE49BD9B7C32BC5FF6D63C47DE963D46D8873DF303B73D2F0719BDFDA060BD1B12363D35128D3D7555353E681295BDADD383BDE1279F3D23EA873DE1ED38BD40C3A33D1AA8393D50742FBEBE462BBDD051D88A3BA5213E7C8064BD96E5F9BC214D713D8E3E3E3E3E4C983C1816323DED93BA3D405DD43D497060BC2C9CE0BC7131B93C30739C3D958186BDECD6923D07FF3F3E7EE640BD0272D53DB0DD38BE332C1D3D7CD11CBD5FB5AB3D94F2BB3D650D08BDC4C67BBC08B02C3D87C7313D74DDA33DBA77E63DE276B43D15F044BCC45EF4BDD690C7BD2894033EBF23DA3B463319BE549CA8BC4E79AE3DF7971DBEFF42703D7E61BABDB2DCD8BC6CAEE8BD362C853D3204433BC4C44EBD8F9A2ABE1A8952BEC0D6383D4007823C88384E3E62BD793D3CC643BD94D9813D6D355E3D94F1263C46189EBC20B5B7BD1C5227BEDB0E00BE04EB653CFBF0103EDC9109BD4AB901BE57DC513EFE2E393D10259DBD70510F3D4C1775BB2879BCBD658966BDD5EE81BE720D2B3DAA3C27BE91DB20BDD79BCEBD220216BE41EBEE3DAB630C3EF473853CF2CED3BC9272B8BDE22568BD3230803D78E2F2BC0060873DCD8ED0BD91AA943DDD043E3EADFF643D8CB6E83C586FD83C5FF7903D4A4A263E9D7E193E53F6D9B35087E23DC40E8FBEC0327CBA2B68923D82ECDF3D0463783C64943CBDBE63623D32F716BDC2E10A3E50BC123D4876893E36F349BE0AFC843DB44113BDE0A734BD780F8DBD05B1513E7E1F263DAE17DABDDC2B32BD730472BD3450053DE48930BCD783B0BC74A9A83C7AF32ABC499CE03D9C91EEBC0A415CBD91ECF43D408FB7BC05918EBD37867ABD697218BD6E1EC8BCE0E0413D2CD8363D3DF9EBBDD0A89C3DE0FDAFBD717D58BD8C9754BD5303873DE744A2BD2E8899BDA19FA23C7F0B4BBC41A33E3D50D0D23CDF6693BD9291A8BCE755603C5806DB3B9672F0BCAE99A73C6CF4093D32FBE2BB9C8B98BC7C5991BD2923DE3D70E4343CC6957B3D834F30BD,'2026-12-03 06:59:03'),
(60,'Tên: Hộp Quà Tết Sum Vầy Healthy 2026. Danh mục: Hộp Quà & Combo Sức Khỏe. Thương hiệu: Sweetie Present. Giá từ: 413000.00 VND. Nhãn dinh dưỡng: High-Fiber. Dị ứng: TREE_NUT, GLUTEN, EGG. Thành phần: Biscotti, bánh ngói hạnh nhân, socola hạt chia, kẹo dẻo lựu đỏ. Mô tả: Hộp Quà Tết Sum Vầy Healthy 2026 được chế biến thủ công từ nguyên liệu tuyển chọn, phù hợp xu hướng ăn uống lành mạnh tại The Sweet Lab.. Calories: 430,0 kcal, Sugar: 13,0g, Protein: 10,5g, Carb: 44,0g, Fiber: 8,5g, Fat: 23,0g','8f9a72f19551967c830f1bd5e520d3d3ce68ece702bc11bc5bd30fab8d607fe5',0x7AA03BBE2153CC3DA239C13DD6C902BDDCBF27BE49CEF83D1604D23D0E2B9F3D71C6553DC46A883D6E0E493E7672F6BD1BB405BE954606BE28DC0EBD2ED88CBD3860BC3C7EB3C13DB90824BE6ADBEBBDF1A759BCDB3B3E3D634A53BC2487C83DD6AB82BD53EB1CBE0E3DB2BD9062A93D9CD5DDBCAF3F7FBD97EE593DFC6AAA3E168D3DBD9419BA3A3BDA5B3C5EBEC6BD48B463BDECBB6BBEB6042B3C09AC063CD60BFFBCD85BC1BDBCAA86BD6BE341BE4EF4793DC864043C041909BE25909F3DEA1BA93C6DFFA83D6D9637BE701ED03D14CC73BCF5550A3E9CAADC3C42DEA63ADF99EABD119005BDBF3299BC18175B3C341E65BCAE2BBA3D8540DABDBCC721BD462A683D8B1DADBD760CAABD9C6A6D3CEAC3DDBCCEE3183DFE7CBC3D812914BE4CA030BD8E48983CD53D63BC00DBAD3D7DDE1BBCF90784BDBFE5423CF80704BE58240B3B120A4A3D1EE7993D934D0ABE6C7F00BE1F7C183E8B7A99BDD3551C3ED340DA3CC96190BD08F9C9BCC0D0893AC2B05A3D9EBB093CC0D399BD98EB41BD441607BD8A9D18BEC036B03BD45BC83D44169C3C43F1393D3677C83DD8E12CBD4DCE59BEEED4AC3B7CF0113EFF7718BB767EEB3DF24B393DA4A2E0BDE03C42BC406E053DBF5D0EBECB88CCBD64892A3D8AEF73BD7D1396BD9A82D73BDECEB0BD26F3DE3D2A3D43BD74C3193DCA57A9BBAD10E5BD44C107BED6E14B3E974E010BFFE93B3C9D8AA4BCA92C0F3E18392D3DFECEC63D2143B63D875D05BE9E2FC6BDF9EC483C3D3636BD3D8434BE7AF6BBBDDC49F7BD50A4F4BB88C174BC78BE96BDB87F273C6607FDBD09AB893D6A7D7D3D0F7069BD8CBF09BE72589D3C1A3FA1BB2AD8923DF0506E3DF31294BC8CD897BD290B05BE952C6F3DB81B303E547C273D2A62A6BDAD4224BE098339BEADC5093C06A0BCBCCAC96F3D7BF22CBDE2FB0D3EEB54193EAB3869BCC687043EC859B13BFB51B23CDEAF5CBDE06DD53D546775BAEAD6F93D0F00B6BCE54018BE0392C8BC10F732BE9B1749BC01FA1F3D5CD2BFBD447A883D186DEC3C794D97BD9B310B3E1681E13D88FA0D3CBE5C84BD0A3C09BE2A9BADBD48A69DBDDA7D36BD1DDF453DD622723D6A5DB63DA26694BCAB8F5CBDC5AD8E3DE74A173D8CF4E93D888DEEBCE8470C3E902BFC3A1830B23DED13943DADEC813DE1A1B23C40941139FB0CAB3CE860643DAFAA943DE53E9BBD77BC89BD7025D23DCEDCC63D7D2292BC9DFCA03DD50D003E35A2213E196596BDC72D068BA6B07C3D8E91203EF332CDBD57E4123E0069743DEAECADBCC826F53DF0DD383D0C0DD33DF6E5F5BCECA35D3D350E81BD7F9CF13D248B94BD7EFD043E5F3F4F3E5A27A13C18DE20BB333FDBBCAD627A3C0BF3A4BD25F0C33D5FD58DBD172130BCE1298BBDC3599C3C9187223E5E95723D3C677B3C20A76C3D9077843DD07F8CBE97BD3ABE764B503D28BBE73DBAA01BBE11B8793E0258AD3C7595C2BD98869A3DCD8F83BCE8B0F63C689B63BC209A5A3A563D863C1078B9BD64E6ED3B21AA17BE7996DFBD7CF6493BB6519D3E28FE573C7165B5BD4250C03DD047133D9DE6AF3DFE9FF2BB7B849CBB48F14EBEA01525BEE4C883BD3A5BC03DE01C97BB482FEBBD5BC4E33D550730BDC60FA8BDE826B4BDEEA8D33DF75E25BE9A03603C5EB54FBEBEA72FBD42A3A1BD5038A6BDCA8DB0BD0C4104BC4ECDF13DA63C703E2EA0A93D644537BE3C21E5BCE0A476BD44252ABD171BCDBBFD57873CFA918CBD399D023D6898223EC86E453D6B4547BDE7E58A3DEA579A3D0F4AF33CEF890C3EDB28DAB35A49153E06C09DBEAA42EABD0025FD3C9225C53DB0D905BE646A50BD0D011F3D86CAF13C8236F33D367712BDCE1B243E8E8228BE9EF2263D6F937CBD2844FE3D66F009BE25DB953E2071F3BCBA5819BE3F99103D6BC41FBC12ED1EBC6C140CBCEEDC4ABE4AFC08BC688E56BC2081C9BC9555BABDD8DF78BCCFA1233D046D6D3CB89017BE46F51CBE53D7A4BDCC93E9BCE10DC5BCBE337F3D39169FBDD0918E3D171CF93DC34176BD1FA0EF3BBA434C3CD0DDB93C022254BE3F49A63D38D222BD26FBD7BC147DE3BCD469BEBD866A893C8A71123EA84506BC2679A0BD41D91D3D9E82843D6B2775BD6941043D611AB53C9EB0043EDD1C973BE4E6BFBDF08DBABD,'2026-12-03 06:59:03');
/*!40000 ALTER TABLE `product_vectors` ENABLE KEYS */;
UNLOCK TABLES;
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;

--
-- Table structure for table `products`
--

DROP TABLE IF EXISTS `products`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `products` (
  `id` bigint(20) NOT NULL AUTO_INCREMENT,
  `created_at` datetime(6) NOT NULL,
  `description` text DEFAULT NULL,
  `ingredients` text DEFAULT NULL,
  `name` varchar(255) NOT NULL,
  `shelf_life_days` int(11) DEFAULT NULL,
  `slug` varchar(255) NOT NULL,
  `status` enum('ACTIVE','INACTIVE','OUT_OF_STOCK') NOT NULL,
  `storage_instruction` varchar(255) DEFAULT NULL,
  `updated_at` datetime(6) NOT NULL,
  `brand_id` bigint(20) NOT NULL,
  `category_id` bigint(20) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `UKostq1ec3toafnjok09y9l7dox` (`slug`),
  KEY `FKa3a4mpsfdf4d2y6r8ra3sc8mv` (`brand_id`),
  KEY `FKog2rp4qthbtt2lfyhfo32lsw9` (`category_id`),
  CONSTRAINT `FKa3a4mpsfdf4d2y6r8ra3sc8mv` FOREIGN KEY (`brand_id`) REFERENCES `brands` (`id`),
  CONSTRAINT `FKog2rp4qthbtt2lfyhfo32lsw9` FOREIGN KEY (`category_id`) REFERENCES `categories` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=61 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `products`
--

SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
LOCK TABLES `products` WRITE;
/*!40000 ALTER TABLE `products` DISABLE KEYS */;
INSERT INTO `products` VALUES
(1,'2026-12-03 06:58:47.000000','Socola Đen Bến Tre 70% Nguyên Chất được chế biến thủ công từ nguyên liệu tuyển chọn, phù hợp xu hướng ăn uống lành mạnh tại The Sweet Lab.','Cacao Bến Tre 70%, bơ cacao, đường dừa hữu cơ','Socola Đen Bến Tre 70% Nguyên Chất',365,'socola-den-ben-tre-70','ACTIVE','Bảo quản nơi khô ráo 18-22°C','2026-12-03 06:58:47.000000',2,1),
(2,'2026-12-03 06:58:47.000000','Socola Đen Bến Tre 85% Ít Ngọt được chế biến thủ công từ nguyên liệu tuyển chọn, phù hợp xu hướng ăn uống lành mạnh tại The Sweet Lab.','Cacao Bến Tre 85%, bơ cacao nguyên chất, mật hoa dừa','Socola Đen Bến Tre 85% Ít Ngọt',365,'socola-den-ben-tre-85','ACTIVE','Bảo quản nơi khô ráo 18-22°C','2026-12-03 06:58:47.000000',2,1),
(3,'2026-12-03 06:58:47.000000','Socola Đen 100% Cacao Nguyên Bản được chế biến thủ công từ nguyên liệu tuyển chọn, phù hợp xu hướng ăn uống lành mạnh tại The Sweet Lab.','100% hạt cacao Bến Tre rang mộc','Socola Đen 100% Cacao Nguyên Bản',365,'socola-den-100-nguyen-ban','ACTIVE','Bảo quản nơi khô ráo 18-22°C','2026-12-03 06:58:47.000000',2,1),
(4,'2026-12-03 06:58:47.000000','Socola Tươi Nama Dừa Hữu Cơ được chế biến thủ công từ nguyên liệu tuyển chọn, phù hợp xu hướng ăn uống lành mạnh tại The Sweet Lab.','Cacao nguyên chất, nước cốt dừa hữu cơ, mật hoa dừa','Socola Tươi Nama Dừa Hữu Cơ',30,'socola-tuoi-nama-dua','ACTIVE','Bảo quản ngăn mát 2-6°C','2026-12-03 06:58:47.000000',6,1),
(5,'2026-12-03 06:58:47.000000','Socola Tươi Nama Matcha Nhật Bản được chế biến thủ công từ nguyên liệu tuyển chọn, phù hợp xu hướng ăn uống lành mạnh tại The Sweet Lab.','Bơ cacao, bột matcha Uji, nước cốt dừa, erythritol','Socola Tươi Nama Matcha Nhật Bản',30,'socola-tuoi-nama-matcha','ACTIVE','Bảo quản ngăn mát 2-6°C','2026-12-03 06:58:47.000000',6,1),
(6,'2026-12-03 06:58:47.000000','Socola Tươi Nama Hạt Phỉ Rang được chế biến thủ công từ nguyên liệu tuyển chọn, phù hợp xu hướng ăn uống lành mạnh tại The Sweet Lab.','Socola đen 72%, bơ hạt phỉ rang, nước cốt dừa','Socola Tươi Nama Hạt Phỉ Rang',30,'socola-tuoi-nama-hat-phi','ACTIVE','Bảo quản ngăn mát 2-6°C','2026-12-03 06:58:47.000000',6,1),
(7,'2026-12-03 06:58:47.000000','Socola Hạnh Nhân Rang Mật Ong được chế biến thủ công từ nguyên liệu tuyển chọn, phù hợp xu hướng ăn uống lành mạnh tại The Sweet Lab.','Hạnh nhân Mỹ rang giòn, socola đen 70%, mật ong hoa cà phê','Socola Hạnh Nhân Rang Mật Ong',180,'socola-hanh-nhan-mat-ong','ACTIVE','Bảo quản nơi thoáng mát dưới 24°C','2026-12-03 06:58:47.000000',1,1),
(8,'2026-12-03 06:58:47.000000','Socola Keto La Hán Quả 75% được chế biến thủ công từ nguyên liệu tuyển chọn, phù hợp xu hướng ăn uống lành mạnh tại The Sweet Lab.','Cacao khối, bơ cacao, chiết xuất La Hán Quả, chất xơ inulin','Socola Keto La Hán Quả 75%',365,'socola-keto-la-han-qua','ACTIVE','Bảo quản nơi khô ráo 18-22°C','2026-12-03 06:58:47.000000',5,1),
(9,'2026-12-03 06:58:47.000000','Socola Đen Muối Biển Cam Thảo được chế biến thủ công từ nguyên liệu tuyển chọn, phù hợp xu hướng ăn uống lành mạnh tại The Sweet Lab.','Cacao 72%, muối biển Tuyết Diêm, vỏ cam sấy dẻo','Socola Đen Muối Biển Cam Thảo',270,'socola-den-muoi-bien','ACTIVE','Bảo quản nơi khô ráo 18-22°C','2026-12-03 06:58:47.000000',2,1),
(10,'2026-12-03 06:58:47.000000','Socola Hạt Chia & Việt Quất Sấy được chế biến thủ công từ nguyên liệu tuyển chọn, phù hợp xu hướng ăn uống lành mạnh tại The Sweet Lab.','Socola đen 70%, hạt chia hữu cơ, việt quất sấy lạnh','Socola Hạt Chia & Việt Quất Sấy',240,'socola-hat-chia-viet-quat','ACTIVE','Bảo quản nơi khô ráo 18-22°C','2026-12-03 06:58:47.000000',1,1),
(11,'2026-12-03 06:58:47.000000','Socola Tươi Nama Cà Phê Arabica được chế biến thủ công từ nguyên liệu tuyển chọn, phù hợp xu hướng ăn uống lành mạnh tại The Sweet Lab.','Socola đen, cà phê Arabica Cầu Đất, kem dừa hữu cơ','Socola Tươi Nama Cà Phê Arabica',30,'socola-tuoi-nama-ca-phe','ACTIVE','Bảo quản ngăn mát 2-6°C','2026-12-03 06:58:47.000000',6,1),
(12,'2026-12-03 06:58:47.000000','Socola Sữa Hạt Điều Thuần Chay được chế biến thủ công từ nguyên liệu tuyển chọn, phù hợp xu hướng ăn uống lành mạnh tại The Sweet Lab.','Cacao 55%, sữa hạt điều rang, đường hoa dừa','Socola Sữa Hạt Điều Thuần Chay',180,'socola-sua-hat-dieu','ACTIVE','Bảo quản nơi mát dưới 22°C','2026-12-03 06:58:47.000000',6,1),
(13,'2026-12-03 06:58:47.000000','Thanh Socola Protein Bơ Đậu Phộng được chế biến thủ công từ nguyên liệu tuyển chọn, phù hợp xu hướng ăn uống lành mạnh tại The Sweet Lab.','Socola đen 70%, bơ đậu phộng nguyên chất, đạm đậu Hà Lan','Thanh Socola Protein Bơ Đậu Phộng',150,'thanh-socola-protein-dau-phong','ACTIVE','Bảo quản nơi khô ráo','2026-12-03 06:58:47.000000',8,1),
(14,'2026-12-03 06:58:47.000000','Socola Đen Gừng Mật Hoa Dừa được chế biến thủ công từ nguyên liệu tuyển chọn, phù hợp xu hướng ăn uống lành mạnh tại The Sweet Lab.','Cacao Bến Tre 75%, gừng non sấy dẻo, mật hoa dừa','Socola Đen Gừng Mật Hoa Dừa',270,'socola-den-gung-mat-hoa-dua','ACTIVE','Bảo quản nơi khô ráo 18-22°C','2026-12-03 06:58:47.000000',2,1),
(15,'2026-12-03 06:58:47.000000','Viên Socola Truffle Hạt Óc Chó được chế biến thủ công từ nguyên liệu tuyển chọn, phù hợp xu hướng ăn uống lành mạnh tại The Sweet Lab.','Ganache socola đen 72%, hạt óc chó Chandler, bột cacao','Viên Socola Truffle Hạt Óc Chó',45,'vien-socola-truffle-oc-cho','ACTIVE','Bảo quản ngăn mát 4-8°C','2026-12-03 06:58:47.000000',1,1),
(16,'2026-12-03 06:58:47.000000','Bánh Ngói Hạnh Nhân Tuiles Siêu Mỏng được chế biến thủ công từ nguyên liệu tuyển chọn, phù hợp xu hướng ăn uống lành mạnh tại The Sweet Lab.','Hạnh nhân lát 65%, lòng trắng trứng, bơ lạt, đường ăn kiêng','Bánh Ngói Hạnh Nhân Tuiles Siêu Mỏng',60,'banh-ngoi-hanh-nhan-tuiles','ACTIVE','Đậy kín nắp sau khi mở','2026-12-03 06:58:47.000000',3,2),
(17,'2026-12-03 06:58:47.000000','Biscotti Nguyên Cám Hạt Tổng Hợp được chế biến thủ công từ nguyên liệu tuyển chọn, phù hợp xu hướng ăn uống lành mạnh tại The Sweet Lab.','Bột mì nguyên cám, hạnh nhân, óc chó, hạt bí, nam việt quất','Biscotti Nguyên Cám Hạt Tổng Hợp',90,'biscotti-nguyen-cam-hat-tong-hop','ACTIVE','Bảo quản nơi khô ráo, kín gió','2026-12-03 06:58:47.000000',3,2),
(18,'2026-12-03 06:58:47.000000','Biscotti Matcha Hạt Điều Giòn Tan được chế biến thủ công từ nguyên liệu tuyển chọn, phù hợp xu hướng ăn uống lành mạnh tại The Sweet Lab.','Bột mì nguyên cám, bột matcha, hạt điều, mật ong rừng','Biscotti Matcha Hạt Điều Giòn Tan',90,'biscotti-matcha-hat-dieu','ACTIVE','Bảo quản nơi khô ráo, kín gió','2026-12-03 06:58:47.000000',3,2),
(19,'2026-12-03 06:58:47.000000','Bánh Quy Yến Mạch Socola Đen được chế biến thủ công từ nguyên liệu tuyển chọn, phù hợp xu hướng ăn uống lành mạnh tại The Sweet Lab.','Yến mạch cán dẹt, socola chip 70%, dầu dừa, mật hoa dừa','Bánh Quy Yến Mạch Socola Đen',75,'banh-quy-yen-mach-socola','ACTIVE','Bảo quản nơi khô ráo','2026-12-03 06:58:47.000000',8,2),
(20,'2026-12-03 06:58:47.000000','Bánh Bông Lan Keto Bột Hạnh Nhân được chế biến thủ công từ nguyên liệu tuyển chọn, phù hợp xu hướng ăn uống lành mạnh tại The Sweet Lab.','Bột hạnh nhân Mỹ, trứng gà ta, bơ Anchor, La Hán Quả','Bánh Bông Lan Keto Bột Hạnh Nhân',14,'banh-bong-lan-keto-hanh-nhan','ACTIVE','Bảo quản ngăn mát tủ lạnh','2026-12-03 06:58:47.000000',5,2),
(21,'2026-12-03 06:58:47.000000','Bánh Tart Trứng Keto Không Bột Mì được chế biến thủ công từ nguyên liệu tuyển chọn, phù hợp xu hướng ăn uống lành mạnh tại The Sweet Lab.','Bột hạnh nhân, lòng đỏ trứng, kem tươi whipping, erythritol','Bánh Tart Trứng Keto Không Bột Mì',7,'banh-tart-trung-keto','ACTIVE','Bảo quản ngăn mát 2-5°C','2026-12-03 06:58:47.000000',5,2),
(22,'2026-12-03 06:58:47.000000','Thanh Granola Nướng Mật Ong & Hạt được chế biến thủ công từ nguyên liệu tuyển chọn, phù hợp xu hướng ăn uống lành mạnh tại The Sweet Lab.','Yến mạch, hạt bí, hạnh nhân, hạt hướng dương, mật ong','Thanh Granola Nướng Mật Ong & Hạt',90,'thanh-granola-mat-ong-hat','ACTIVE','Bảo quản nơi thoáng mát','2026-12-03 06:58:47.000000',3,2),
(23,'2026-12-03 06:58:47.000000','Bánh Quy Protein Bơ Đậu Phộng được chế biến thủ công từ nguyên liệu tuyển chọn, phù hợp xu hướng ăn uống lành mạnh tại The Sweet Lab.','Bơ đậu phộng, đạm whey cô lập, bột yến mạch, stevia','Bánh Quy Protein Bơ Đậu Phộng',60,'banh-quy-protein-dau-phong','ACTIVE','Bảo quản nơi khô ráo','2026-12-03 06:58:47.000000',8,2),
(24,'2026-12-03 06:58:47.000000','Bánh Muffin Chuối Yến Mạch Clean được chế biến thủ công từ nguyên liệu tuyển chọn, phù hợp xu hướng ăn uống lành mạnh tại The Sweet Lab.','Chuối Laba chín, bột yến mạch, hạt óc chó, trứng gà','Bánh Muffin Chuối Yến Mạch Clean',10,'banh-muffin-chuoi-yen-mach','ACTIVE','Bảo quản ngăn mát tủ lạnh','2026-12-03 06:58:47.000000',8,2),
(25,'2026-12-03 06:58:47.000000','Bánh Quy Dừa Nướng Keto Thuần Chay được chế biến thủ công từ nguyên liệu tuyển chọn, phù hợp xu hướng ăn uống lành mạnh tại The Sweet Lab.','Cơm dừa sấy, bột dừa hữu cơ, dầu dừa, La Hán Quả','Bánh Quy Dừa Nướng Keto Thuần Chay',90,'banh-quy-dua-nuong-keto','ACTIVE','Bảo quản nơi khô ráo, kín gió','2026-12-03 06:58:47.000000',5,2),
(26,'2026-12-03 06:58:47.000000','Bánh Brownie Đậu Đen Socola Healthy được chế biến thủ công từ nguyên liệu tuyển chọn, phù hợp xu hướng ăn uống lành mạnh tại The Sweet Lab.','Đậu đen xanh lòng, bột cacao nguyên chất, dầu dừa, mật hoa dừa','Bánh Brownie Đậu Đen Socola Healthy',14,'banh-brownie-dau-den','ACTIVE','Bảo quản ngăn mát 2-6°C','2026-12-03 06:58:47.000000',1,2),
(27,'2026-12-03 06:58:47.000000','Bánh Quy Hạt Chia & Mè Đen được chế biến thủ công từ nguyên liệu tuyển chọn, phù hợp xu hướng ăn uống lành mạnh tại The Sweet Lab.','Bột mì nguyên cám, mè đen rang, hạt chia, dầu ô liu','Bánh Quy Hạt Chia & Mè Đen',90,'banh-quy-hat-chia-me-den','ACTIVE','Bảo quản nơi khô ráo','2026-12-03 06:58:47.000000',3,2),
(28,'2026-12-03 06:58:47.000000','Bánh Cracker Hạt Lanh Phô Mai Keto được chế biến thủ công từ nguyên liệu tuyển chọn, phù hợp xu hướng ăn uống lành mạnh tại The Sweet Lab.','Hạt lanh vàng, bột hạnh nhân, phô mai Parmesan, hương thảo','Bánh Cracker Hạt Lanh Phô Mai Keto',60,'banh-cracker-hat-lanh-keto','ACTIVE','Đậy kín sau khi sử dụng','2026-12-03 06:58:47.000000',5,2),
(29,'2026-12-03 06:58:47.000000','Bánh Quy Gừng Quế Nguyên Cám được chế biến thủ công từ nguyên liệu tuyển chọn, phù hợp xu hướng ăn uống lành mạnh tại The Sweet Lab.','Bột mì nguyên cám, gừng tươi, bột quế, mật mía hữu cơ','Bánh Quy Gừng Quế Nguyên Cám',90,'banh-quy-gung-que-nguyen-cam','ACTIVE','Bảo quản nơi khô ráo','2026-12-03 06:58:47.000000',1,2),
(30,'2026-12-03 06:58:47.000000','Bánh Ngói Hạt Bí & Hạt Điều được chế biến thủ công từ nguyên liệu tuyển chọn, phù hợp xu hướng ăn uống lành mạnh tại The Sweet Lab.','Hạt bí xanh, hạt điều vỡ, lòng trắng trứng, stevia','Bánh Ngói Hạt Bí & Hạt Điều',60,'banh-ngoi-hat-bi-hat-dieu','ACTIVE','Bảo quản nơi khô ráo, kín gió','2026-12-03 06:58:47.000000',8,2),
(31,'2026-12-03 06:58:47.000000','Kẹo Dẻo Dâu Tây Hữu Cơ Thuần Chay được chế biến thủ công từ nguyên liệu tuyển chọn, phù hợp xu hướng ăn uống lành mạnh tại The Sweet Lab.','Nước ép dâu tây Đà Lạt, pectin táo, siro gạo lứt, vitamin C','Kẹo Dẻo Dâu Tây Hữu Cơ Thuần Chay',180,'keo-deo-dau-tay-huu-co','ACTIVE','Bảo quản nơi khô ráo dưới 25°C','2026-12-03 06:58:47.000000',4,3),
(32,'2026-12-03 06:58:47.000000','Kẹo Dẻo Việt Quất & Chống Oxy Hóa được chế biến thủ công từ nguyên liệu tuyển chọn, phù hợp xu hướng ăn uống lành mạnh tại The Sweet Lab.','Nước ép việt quất, pectin táo, chiết xuất cơm cháy, mật hoa dừa','Kẹo Dẻo Việt Quất & Chống Oxy Hóa',180,'keo-deo-viet-quat','ACTIVE','Bảo quản nơi khô ráo dưới 25°C','2026-12-03 06:58:47.000000',4,3),
(33,'2026-12-03 06:58:47.000000','Kẹo Dẻo Mâm Xôi Đỏ Không Đường được chế biến thủ công từ nguyên liệu tuyển chọn, phù hợp xu hướng ăn uống lành mạnh tại The Sweet Lab.','Nước ép mâm xôi, chất xơ hòa tan, erythritol, pectin táo','Kẹo Dẻo Mâm Xôi Đỏ Không Đường',180,'keo-deo-mam-xoi-khong-duong','ACTIVE','Bảo quản nơi khô ráo dưới 25°C','2026-12-03 06:58:47.000000',4,3),
(34,'2026-12-03 06:58:47.000000','Kẹo Dẻo Cam Chanh Dây Vitamin C được chế biến thủ công từ nguyên liệu tuyển chọn, phù hợp xu hướng ăn uống lành mạnh tại The Sweet Lab.','Nước ép cam vàng, chanh dây, pectin táo, vitamin C tự nhiên','Kẹo Dẻo Cam Chanh Dây Vitamin C',180,'keo-deo-cam-chanh-day','ACTIVE','Bảo quản nơi khô ráo dưới 25°C','2026-12-03 06:58:47.000000',4,3),
(35,'2026-12-03 06:58:47.000000','Kẹo Dẻo Xoài Cát & Hạt Chia được chế biến thủ công từ nguyên liệu tuyển chọn, phù hợp xu hướng ăn uống lành mạnh tại The Sweet Lab.','Xoài cát Hòa Lộc, hạt chia hữu cơ, pectin táo, nước cốt chanh','Kẹo Dẻo Xoài Cát & Hạt Chia',150,'keo-deo-xoai-hat-chia','ACTIVE','Bảo quản nơi khô ráo dưới 25°C','2026-12-03 06:58:47.000000',4,3),
(36,'2026-12-03 06:58:47.000000','Kẹo Dẻo Táo Xanh & Cần Tây Detox được chế biến thủ công từ nguyên liệu tuyển chọn, phù hợp xu hướng ăn uống lành mạnh tại The Sweet Lab.','Nước ép táo xanh, bột cần tây sấy lạnh, pectin, stevia','Kẹo Dẻo Táo Xanh & Cần Tây Detox',180,'keo-deo-tao-xanh-can-tay','ACTIVE','Bảo quản nơi khô ráo dưới 25°C','2026-12-03 06:58:47.000000',1,3),
(37,'2026-12-03 06:58:47.000000','Kẹo Dẻo Gừng Mật Ong Ấm Cổ được chế biến thủ công từ nguyên liệu tuyển chọn, phù hợp xu hướng ăn uống lành mạnh tại The Sweet Lab.','Chiết xuất gừng tươi, mật ong hoa nhãn, pectin táo, chanh','Kẹo Dẻo Gừng Mật Ong Ấm Cổ',180,'keo-deo-gung-mat-ong','ACTIVE','Bảo quản nơi khô ráo dưới 25°C','2026-12-03 06:58:47.000000',1,3),
(38,'2026-12-03 06:58:47.000000','Kẹo Dẻo Keto Chanh Bạc Hà được chế biến thủ công từ nguyên liệu tuyển chọn, phù hợp xu hướng ăn uống lành mạnh tại The Sweet Lab.','Nước cốt chanh tươi, tinh dầu bạc hà, erythritol, inulin','Kẹo Dẻo Keto Chanh Bạc Hà',180,'keo-deo-keto-chanh-bac-ha','ACTIVE','Bảo quản nơi khô ráo dưới 25°C','2026-12-03 06:58:47.000000',5,3),
(39,'2026-12-03 06:58:47.000000','Kẹo Dẻo Lựu Đỏ Collagen Thực Vật được chế biến thủ công từ nguyên liệu tuyển chọn, phù hợp xu hướng ăn uống lành mạnh tại The Sweet Lab.','Nước ép lựu đỏ, chiết xuất tảo biển, vitamin C, pectin','Kẹo Dẻo Lựu Đỏ Collagen Thực Vật',180,'keo-deo-luu-do-collagen','ACTIVE','Bảo quản nơi khô ráo dưới 25°C','2026-12-03 06:58:47.000000',4,3),
(40,'2026-12-03 06:58:47.000000','Kẹo Dẻo Nho Đen & Vitamin B được chế biến thủ công từ nguyên liệu tuyển chọn, phù hợp xu hướng ăn uống lành mạnh tại The Sweet Lab.','Nước ép nho đen hữu cơ, phức hợp vitamin B, pectin táo','Kẹo Dẻo Nho Đen & Vitamin B',180,'keo-deo-nho-den-vitamin-b','ACTIVE','Bảo quản nơi khô ráo dưới 25°C','2026-12-03 06:58:47.000000',4,3),
(41,'2026-12-03 06:58:47.000000','Kẹo Dẻo Dứa Thơm & Nghệ Curcumin được chế biến thủ công từ nguyên liệu tuyển chọn, phù hợp xu hướng ăn uống lành mạnh tại The Sweet Lab.','Nước ép dứa, tinh bột nghệ nano, tiêu đen, pectin táo','Kẹo Dẻo Dứa Thơm & Nghệ Curcumin',180,'keo-deo-dua-nghe-curcumin','ACTIVE','Bảo quản nơi khô ráo dưới 25°C','2026-12-03 06:58:47.000000',1,3),
(42,'2026-12-03 06:58:47.000000','Kẹo Dẻo Trái Cây Nhiệt Đới Mix được chế biến thủ công từ nguyên liệu tuyển chọn, phù hợp xu hướng ăn uống lành mạnh tại The Sweet Lab.','Ổi hồng, xoài, chanh dây, thanh long đỏ, pectin táo','Kẹo Dẻo Trái Cây Nhiệt Đới Mix',180,'keo-deo-trai-cay-nhiet-doi','ACTIVE','Bảo quản nơi khô ráo dưới 25°C','2026-12-03 06:58:47.000000',4,3),
(43,'2026-12-03 06:58:47.000000','Kẹo Dẻo Đào & Trà Ô Long được chế biến thủ công từ nguyên liệu tuyển chọn, phù hợp xu hướng ăn uống lành mạnh tại The Sweet Lab.','Trà Ô Long Bảo Lộc, nước ép đào, pectin táo, mật hoa dừa','Kẹo Dẻo Đào & Trà Ô Long',180,'keo-deo-dao-tra-o-long','ACTIVE','Bảo quản nơi khô ráo dưới 25°C','2026-12-03 06:58:47.000000',1,3),
(44,'2026-12-03 06:58:47.000000','Kẹo Dẻo Atiso Đỏ & Hoa Cúc được chế biến thủ công từ nguyên liệu tuyển chọn, phù hợp xu hướng ăn uống lành mạnh tại The Sweet Lab.','Chiết xuất atiso đỏ (Hibiscus), hoa cúc, pectin, la hán quả','Kẹo Dẻo Atiso Đỏ & Hoa Cúc',180,'keo-deo-atiso-do-hoa-cuc','ACTIVE','Bảo quản nơi khô ráo dưới 25°C','2026-12-03 06:58:47.000000',4,3),
(45,'2026-12-03 06:58:47.000000','Kẹo Dẻo Cà Phê Sữa Dừa Thuần Chay được chế biến thủ công từ nguyên liệu tuyển chọn, phù hợp xu hướng ăn uống lành mạnh tại The Sweet Lab.','Cà phê Arabica, nước cốt dừa, pectin táo, mật hoa dừa','Kẹo Dẻo Cà Phê Sữa Dừa Thuần Chay',150,'keo-deo-ca-phe-sua-dua','ACTIVE','Bảo quản nơi khô ráo dưới 25°C','2026-12-03 06:58:47.000000',1,3),
(46,'2026-12-03 06:58:47.000000','Hộp Quà An Khang – Socola & Trà Thảo Mộc được chế biến thủ công từ nguyên liệu tuyển chọn, phù hợp xu hướng ăn uống lành mạnh tại The Sweet Lab.','Socola đen 70%, socola hạt chia, trà hoa cúc, hộp kraft cao cấp','Hộp Quà An Khang – Socola & Trà Thảo Mộc',180,'hop-qua-an-khang-socola','ACTIVE','Bảo quản nơi khô ráo dưới 24°C','2026-12-03 06:58:47.000000',7,4),
(47,'2026-12-03 06:58:47.000000','Combo Eat Clean Dáng Khỏe 7 Ngày được chế biến thủ công từ nguyên liệu tuyển chọn, phù hợp xu hướng ăn uống lành mạnh tại The Sweet Lab.','Biscotti nguyên cám, thanh Granola, bánh ngói hạnh nhân','Combo Eat Clean Dáng Khỏe 7 Ngày',60,'combo-eat-clean-7-ngay','ACTIVE','Bảo quản nơi khô ráo, kín gió','2026-12-03 06:58:47.000000',3,4),
(48,'2026-12-03 06:58:47.000000','Set Quà Keto Low-Carb Chuyên Sâu được chế biến thủ công từ nguyên liệu tuyển chọn, phù hợp xu hướng ăn uống lành mạnh tại The Sweet Lab.','Socola Keto 75%, bánh quy dừa Keto, cracker hạt lanh','Set Quà Keto Low-Carb Chuyên Sâu',60,'set-qua-keto-low-carb','ACTIVE','Bảo quản nơi khô ráo','2026-12-03 06:58:47.000000',5,4),
(49,'2026-12-03 06:58:47.000000','Giỏ Quà Mây Tre Đan Sweetie Deluxe được chế biến thủ công từ nguyên liệu tuyển chọn, phù hợp xu hướng ăn uống lành mạnh tại The Sweet Lab.','Socola Bến Tre, kẹo dẻo BerryZen, Biscotti, giỏ mây thủ công','Giỏ Quà Mây Tre Đan Sweetie Deluxe',90,'gio-qua-may-tre-sweetie-deluxe','ACTIVE','Bảo quản nơi thoáng mát','2026-12-03 06:58:47.000000',7,4),
(50,'2026-12-03 06:58:47.000000','Hộp Quà Thuần Chay Vegan Harmony được chế biến thủ công từ nguyên liệu tuyển chọn, phù hợp xu hướng ăn uống lành mạnh tại The Sweet Lab.','Nama socola dừa, bánh quy yến mạch, kẹo dẻo dâu tây hữu cơ','Hộp Quà Thuần Chay Vegan Harmony',30,'hop-qua-vegan-harmony','ACTIVE','Bảo quản ngăn mát đối với Nama','2026-12-03 06:58:47.000000',7,4),
(51,'2026-12-03 06:58:47.000000','Combo Năng Lượng Gym & Thể Thao được chế biến thủ công từ nguyên liệu tuyển chọn, phù hợp xu hướng ăn uống lành mạnh tại The Sweet Lab.','Thanh socola protein, bánh quy protein đậu phộng, granola','Combo Năng Lượng Gym & Thể Thao',60,'combo-nang-luong-gym','ACTIVE','Bảo quản nơi khô ráo','2026-12-03 06:58:47.000000',8,4),
(52,'2026-12-03 06:58:47.000000','Hộp Quà Tri Ân – Bộ Tứ Socola Bến Tre được chế biến thủ công từ nguyên liệu tuyển chọn, phù hợp xu hướng ăn uống lành mạnh tại The Sweet Lab.','4 thanh socola 70%, 85%, 100% và muối biển cam thảo','Hộp Quà Tri Ân – Bộ Tứ Socola Bến Tre',270,'hop-qua-bo-tu-socola-ben-tre','ACTIVE','Bảo quản nơi khô ráo 18-22°C','2026-12-03 06:58:47.000000',2,4),
(53,'2026-12-03 06:58:47.000000','Combo Văn Phòng Nhẹ Nhàng Không Béo được chế biến thủ công từ nguyên liệu tuyển chọn, phù hợp xu hướng ăn uống lành mạnh tại The Sweet Lab.','Bánh ngói hạnh nhân, kẹo dẻo mâm xôi không đường, trà ô long','Combo Văn Phòng Nhẹ Nhàng Không Béo',60,'combo-van-phong-khong-beo','ACTIVE','Bảo quản nơi khô ráo','2026-12-03 06:58:47.000000',1,4),
(54,'2026-12-03 06:58:47.000000','Hộp Quà Tình Yêu Nama Truffle Box được chế biến thủ công từ nguyên liệu tuyển chọn, phù hợp xu hướng ăn uống lành mạnh tại The Sweet Lab.','Nama socola dừa, Nama matcha, Truffle óc chó kèm thiệp lụa','Hộp Quà Tình Yêu Nama Truffle Box',30,'hop-qua-nama-truffle-box','ACTIVE','Bảo quản ngăn mát 2-6°C','2026-12-03 06:58:47.000000',6,4),
(55,'2026-12-03 06:58:47.000000','Combo Gia Đình – Kẹo Dẻo Trái Cây 4 Vị được chế biến thủ công từ nguyên liệu tuyển chọn, phù hợp xu hướng ăn uống lành mạnh tại The Sweet Lab.','Dâu tây, việt quất, cam chanh dây, xoài hạt chia','Combo Gia Đình – Kẹo Dẻo Trái Cây 4 Vị',180,'combo-gia-dinh-keo-deo-4-vi','ACTIVE','Bảo quản nơi khô ráo dưới 25°C','2026-12-03 06:58:47.000000',4,4),
(56,'2026-12-03 06:58:47.000000','Hộp Quà Doanh Nghiệp Signature VIP được chế biến thủ công từ nguyên liệu tuyển chọn, phù hợp xu hướng ăn uống lành mạnh tại The Sweet Lab.','Socola 85%, bánh ngói hạnh nhân, hạt dinh dưỡng, thiệp thiết kế','Hộp Quà Doanh Nghiệp Signature VIP',90,'hop-qua-doanh-nghiep-vip','ACTIVE','Bảo quản nơi khô ráo dưới 22°C','2026-12-03 06:58:47.000000',7,4),
(57,'2026-12-03 06:58:47.000000','Combo Dành Cho Người Tiểu Đường được chế biến thủ công từ nguyên liệu tuyển chọn, phù hợp xu hướng ăn uống lành mạnh tại The Sweet Lab.','Socola Keto 75%, kẹo dẻo không đường, bánh quy dừa Keto','Combo Dành Cho Người Tiểu Đường',90,'combo-nguoi-tieu-duong','ACTIVE','Bảo quản nơi khô ráo','2026-12-03 06:58:47.000000',5,4),
(58,'2026-12-03 06:58:47.000000','Set Quà Sức Khỏe Mẹ & Bé Yêu được chế biến thủ công từ nguyên liệu tuyển chọn, phù hợp xu hướng ăn uống lành mạnh tại The Sweet Lab.','Kẹo dẻo hữu cơ, bánh quy yến mạch, bánh muffin chuối','Set Quà Sức Khỏe Mẹ & Bé Yêu',30,'set-qua-me-va-be','ACTIVE','Bảo quản nơi mát, kín gió','2026-12-03 06:58:47.000000',1,4),
(59,'2026-12-03 06:58:47.000000','Combo Detox & Thanh Lọc Cơ Thể được chế biến thủ công từ nguyên liệu tuyển chọn, phù hợp xu hướng ăn uống lành mạnh tại The Sweet Lab.','Kẹo dẻo táo xanh cần tây, kẹo dẻo atiso đỏ, trà thảo mộc','Combo Detox & Thanh Lọc Cơ Thể',180,'combo-detox-thanh-loc','ACTIVE','Bảo quản nơi khô ráo','2026-12-03 06:58:47.000000',4,4),
(60,'2026-12-03 06:58:47.000000','Hộp Quà Tết Sum Vầy Healthy 2026 được chế biến thủ công từ nguyên liệu tuyển chọn, phù hợp xu hướng ăn uống lành mạnh tại The Sweet Lab.','Biscotti, bánh ngói hạnh nhân, socola hạt chia, kẹo dẻo lựu đỏ','Hộp Quà Tết Sum Vầy Healthy 2026',60,'hop-qua-tet-sum-vay-healthy','ACTIVE','Bảo quản nơi thoáng mát','2026-12-03 06:58:47.000000',7,4);
/*!40000 ALTER TABLE `products` ENABLE KEYS */;
UNLOCK TABLES;
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;

--
-- Table structure for table `reviews`
--

DROP TABLE IF EXISTS `reviews`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `reviews` (
  `comment` text DEFAULT NULL,
  `created_at` datetime(6) NOT NULL,
  `rating` int(11) NOT NULL,
  `order_id` bigint(20) NOT NULL,
  `product_id` bigint(20) NOT NULL,
  `user_id` bigint(20) DEFAULT NULL,
  `moderation_status` enum('HIDDEN','VISIBLE') NOT NULL DEFAULT 'VISIBLE',
  PRIMARY KEY (`order_id`,`product_id`),
  KEY `FKpl51cejpw4gy5swfar8br9ngi` (`product_id`),
  KEY `FKcgy7qjc1r99dp117y9en6lxye` (`user_id`),
  CONSTRAINT `FKcgy7qjc1r99dp117y9en6lxye` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`),
  CONSTRAINT `FKpl51cejpw4gy5swfar8br9ngi` FOREIGN KEY (`product_id`) REFERENCES `products` (`id`),
  CONSTRAINT `FKqwgq1lxgahsxdspnwqfac6sv6` FOREIGN KEY (`order_id`) REFERENCES `orders` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `reviews`
--

SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
LOCK TABLES `reviews` WRITE;
/*!40000 ALTER TABLE `reviews` DISABLE KEYS */;
INSERT INTO `reviews` VALUES
('Bánh rất thơm, vị ngọt thanh tự nhiên, đóng gói kỹ càng.','2026-12-03 06:58:51.663318',4,10,59,2,'VISIBLE'),
('Rất hợp cho người ăn kiêng, ít đường mà vẫn đậm vị cacao.','2026-12-03 06:58:51.796234',5,11,58,3,'VISIBLE'),
('Giao hàng nhanh, sản phẩm đúng mô tả, sẽ ủng hộ tiếp!','2026-12-03 06:58:51.869323',5,12,57,4,'VISIBLE'),
('Chất lượng tuyệt vời, gia đình mình ai cũng thích.','2026-12-03 06:58:51.999893',5,13,56,5,'VISIBLE'),
('Đóng gói đẹp, vị vừa ăn không bị ngấy, rất đáng tiền.','2026-12-03 06:58:52.203786',4,14,55,2,'VISIBLE'),
('Bánh rất thơm, vị ngọt thanh tự nhiên, đóng gói kỹ càng.','2026-12-03 06:58:52.421777',5,15,54,3,'VISIBLE'),
('Rất hợp cho người ăn kiêng, ít đường mà vẫn đậm vị cacao.','2026-12-03 06:58:52.607788',5,16,53,4,'VISIBLE'),
('Giao hàng nhanh, sản phẩm đúng mô tả, sẽ ủng hộ tiếp!','2026-12-03 06:58:52.799647',5,17,52,5,'VISIBLE'),
('Chất lượng tuyệt vời, gia đình mình ai cũng thích.','2026-12-03 06:58:53.038915',4,18,51,2,'VISIBLE'),
('Đóng gói đẹp, vị vừa ăn không bị ngấy, rất đáng tiền.','2026-12-03 06:58:53.275782',5,19,50,3,'VISIBLE'),
('Bánh rất thơm, vị ngọt thanh tự nhiên, đóng gói kỹ càng.','2026-12-03 06:58:53.455844',5,20,49,4,'VISIBLE'),
('Rất hợp cho người ăn kiêng, ít đường mà vẫn đậm vị cacao.','2026-12-03 06:58:53.693313',5,21,48,5,'VISIBLE'),
('Giao hàng nhanh, sản phẩm đúng mô tả, sẽ ủng hộ tiếp!','2026-12-03 06:58:53.871251',4,22,47,2,'VISIBLE'),
('Chất lượng tuyệt vời, gia đình mình ai cũng thích.','2026-12-03 06:58:54.085738',5,23,46,3,'VISIBLE'),
('Đóng gói đẹp, vị vừa ăn không bị ngấy, rất đáng tiền.','2026-12-03 06:58:54.250638',5,24,45,4,'VISIBLE'),
('Bánh rất thơm, vị ngọt thanh tự nhiên, đóng gói kỹ càng.','2026-12-03 06:58:54.435636',5,25,44,5,'VISIBLE'),
('Bánh rất thơm, vị ngọt thanh tự nhiên, đóng gói kỹ càng.','2026-12-03 06:58:54.677642',4,30,39,2,'VISIBLE'),
('Rất hợp cho người ăn kiêng, ít đường mà vẫn đậm vị cacao.','2026-12-03 06:58:54.869701',5,31,38,3,'VISIBLE'),
('Giao hàng nhanh, sản phẩm đúng mô tả, sẽ ủng hộ tiếp!','2026-12-03 06:58:55.042755',5,32,37,4,'VISIBLE'),
('Chất lượng tuyệt vời, gia đình mình ai cũng thích.','2026-12-03 06:58:55.200327',5,33,36,5,'VISIBLE'),
('Đóng gói đẹp, vị vừa ăn không bị ngấy, rất đáng tiền.','2026-12-03 06:58:55.378435',4,34,35,2,'VISIBLE'),
('Bánh rất thơm, vị ngọt thanh tự nhiên, đóng gói kỹ càng.','2026-12-03 06:58:55.522499',5,35,34,3,'VISIBLE'),
('Rất hợp cho người ăn kiêng, ít đường mà vẫn đậm vị cacao.','2026-12-03 06:58:55.665035',5,36,33,4,'VISIBLE'),
('Giao hàng nhanh, sản phẩm đúng mô tả, sẽ ủng hộ tiếp!','2026-12-03 06:58:55.816536',5,37,32,5,'VISIBLE'),
('Chất lượng tuyệt vời, gia đình mình ai cũng thích.','2026-12-03 06:58:55.960585',4,38,59,2,'VISIBLE');
/*!40000 ALTER TABLE `reviews` ENABLE KEYS */;
UNLOCK TABLES;
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;

--
-- Table structure for table `shipments`
--

DROP TABLE IF EXISTS `shipments`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `shipments` (
  `id` bigint(20) NOT NULL AUTO_INCREMENT,
  `carrier` varchar(255) DEFAULT NULL,
  `delivered_at` datetime(6) DEFAULT NULL,
  `estimated_delivery_at` datetime(6) DEFAULT NULL,
  `shipped_at` datetime(6) DEFAULT NULL,
  `status` enum('DELIVERED','FAILED','IN_TRANSIT','PREPARING','RETURNED') NOT NULL,
  `tracking_code` varchar(255) DEFAULT NULL,
  `order_id` bigint(20) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `UKhrhy2yghr8dampg1jtecuekvp` (`order_id`),
  CONSTRAINT `FKrnt4wht95lxxplspltrg9681s` FOREIGN KEY (`order_id`) REFERENCES `orders` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=40 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `shipments`
--

SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
LOCK TABLES `shipments` WRITE;
/*!40000 ALTER TABLE `shipments` DISABLE KEYS */;
INSERT INTO `shipments` VALUES
(10,'Giao Hàng Nhanh (GHN)','2026-12-03 06:58:51.570621','2026-12-05 06:58:48.169173','2026-12-03 06:58:51.471063','DELIVERED','TSLTRACK1010',10),
(11,'Giao Hàng Tiết Kiệm (GHTK)','2026-12-03 06:58:51.754820','2026-12-05 06:58:48.306160','2026-12-03 06:58:51.702747','DELIVERED','TSLTRACK1011',11),
(12,'Viettel Post','2026-12-03 06:58:51.851553','2026-12-07 06:58:48.461167','2026-12-03 06:58:51.821155','DELIVERED','TSLTRACK1012',12),
(13,'Giao Hàng Nhanh (GHN)','2026-12-03 06:58:51.924789','2026-12-07 06:58:48.592147','2026-12-03 06:58:51.883658','DELIVERED','TSLTRACK1013',13),
(14,'Giao Hàng Tiết Kiệm (GHTK)','2026-12-03 06:58:52.125788','2026-12-05 06:58:48.710183','2026-12-03 06:58:52.053796','DELIVERED','TSLTRACK1014',14),
(15,'Viettel Post','2026-12-03 06:58:52.333798','2026-12-05 06:58:48.838316','2026-12-03 06:58:52.259810','DELIVERED','TSLTRACK1015',15),
(16,'Giao Hàng Nhanh (GHN)','2026-12-03 06:58:52.548443','2026-12-07 06:58:48.943321','2026-12-03 06:58:52.455874','DELIVERED','TSLTRACK1016',16),
(17,'Giao Hàng Tiết Kiệm (GHTK)','2026-12-03 06:58:52.743565','2026-12-07 06:58:49.037322','2026-12-03 06:58:52.653201','DELIVERED','TSLTRACK1017',17),
(18,'Viettel Post','2026-12-03 06:58:52.958886','2026-12-05 06:58:49.119321','2026-12-03 06:58:52.862327','DELIVERED','TSLTRACK1018',18),
(19,'Giao Hàng Nhanh (GHN)','2026-12-03 06:58:53.216468','2026-12-05 06:58:49.216099','2026-12-03 06:58:53.100505','DELIVERED','TSLTRACK1019',19),
(20,'Giao Hàng Tiết Kiệm (GHTK)','2026-12-03 06:58:53.410847','2026-12-07 06:58:49.311827','2026-12-03 06:58:53.318853','DELIVERED','TSLTRACK1020',20),
(21,'Viettel Post','2026-12-03 06:58:53.633309','2026-12-07 06:58:49.393815','2026-12-03 06:58:53.505216','DELIVERED','TSLTRACK1021',21),
(22,'Giao Hàng Nhanh (GHN)','2026-12-03 06:58:53.811250','2026-12-05 06:58:49.518816','2026-12-03 06:58:53.735625','DELIVERED','TSLTRACK1022',22),
(23,'Giao Hàng Tiết Kiệm (GHTK)','2026-12-03 06:58:54.032259','2026-12-05 06:58:49.606830','2026-12-03 06:58:53.956248','DELIVERED','TSLTRACK1023',23),
(24,'Viettel Post','2026-12-03 06:58:54.204660','2026-12-07 06:58:49.672826','2026-12-03 06:58:54.128632','DELIVERED','TSLTRACK1024',24),
(25,'Giao Hàng Nhanh (GHN)','2026-12-03 06:58:54.375692','2026-12-07 06:58:49.749461','2026-12-03 06:58:54.297633','DELIVERED','TSLTRACK1025',25),
(26,NULL,NULL,'2026-12-05 06:58:49.831464',NULL,'PREPARING',NULL,26),
(27,NULL,NULL,'2026-12-05 06:58:49.940101',NULL,'PREPARING',NULL,27),
(28,NULL,NULL,'2026-12-07 06:58:50.042959',NULL,'PREPARING',NULL,28),
(29,NULL,NULL,'2026-12-07 06:58:50.116011',NULL,'PREPARING',NULL,29),
(30,'Viettel Post','2026-12-03 06:58:54.628659','2026-12-05 06:58:50.192070','2026-12-03 06:58:54.549660','DELIVERED','TSLTRACK1030',30),
(31,'Giao Hàng Nhanh (GHN)','2026-12-03 06:58:54.800765','2026-12-05 06:58:50.353664','2026-12-03 06:58:54.715864','DELIVERED','TSLTRACK1031',31),
(32,'Giao Hàng Tiết Kiệm (GHTK)','2026-12-03 06:58:54.982657','2026-12-07 06:58:50.471907','2026-12-03 06:58:54.913690','DELIVERED','TSLTRACK1032',32),
(33,'Viettel Post','2026-12-03 06:58:55.153529','2026-12-07 06:58:50.582869','2026-12-03 06:58:55.082765','DELIVERED','TSLTRACK1033',33),
(34,'Giao Hàng Nhanh (GHN)','2026-12-03 06:58:55.315503','2026-12-05 06:58:50.709788','2026-12-03 06:58:55.241555','DELIVERED','TSLTRACK1034',34),
(35,'Giao Hàng Tiết Kiệm (GHTK)','2026-12-03 06:58:55.474502','2026-12-05 06:58:50.842413','2026-12-03 06:58:55.409505','DELIVERED','TSLTRACK1035',35),
(36,'Viettel Post','2026-12-03 06:58:55.622035','2026-12-07 06:58:50.958129','2026-12-03 06:58:55.560625','DELIVERED','TSLTRACK1036',36),
(37,'Giao Hàng Nhanh (GHN)','2026-12-03 06:58:55.770630','2026-12-07 06:58:51.108029','2026-12-03 06:58:55.698903','DELIVERED','TSLTRACK1037',37),
(38,'Giao Hàng Tiết Kiệm (GHTK)','2026-12-03 06:58:55.915679','2026-12-05 06:58:51.208027','2026-12-03 06:58:55.856422','DELIVERED','TSLTRACK1038',38),
(39,NULL,NULL,'2026-12-05 06:58:51.309804',NULL,'PREPARING',NULL,39);
/*!40000 ALTER TABLE `shipments` ENABLE KEYS */;
UNLOCK TABLES;
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;

--
-- Table structure for table `user_addresses`
--

DROP TABLE IF EXISTS `user_addresses`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `user_addresses` (
  `id` bigint(20) NOT NULL AUTO_INCREMENT,
  `detail_address` varchar(255) NOT NULL,
  `district` varchar(255) NOT NULL,
  `is_default` bit(1) NOT NULL,
  `phone` varchar(255) NOT NULL,
  `province` varchar(255) NOT NULL,
  `recipient_name` varchar(255) NOT NULL,
  `type` enum('HOME','OFFICE','OTHER') NOT NULL,
  `ward` varchar(255) NOT NULL,
  `user_id` bigint(20) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `FKn2fisxyyu3l9wlch3ve2nocgp` (`user_id`),
  CONSTRAINT `FKn2fisxyyu3l9wlch3ve2nocgp` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `user_addresses`
--

SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
LOCK TABLES `user_addresses` WRITE;
/*!40000 ALTER TABLE `user_addresses` DISABLE KEYS */;
INSERT INTO `user_addresses` VALUES
(1,'12 Nguyễn Huệ','Quận 1',0x01,'0902000002','TP. Hồ Chí Minh','Nguyễn Minh Anh','HOME','Phường Bến Nghé',2),
(2,'45 Tú Xương','Quận 3',0x01,'0903000003','TP. Hồ Chí Minh','Trần Hoàng Nam','OFFICE','Phường Võ Thị Sáu',3),
(3,'88 Trần Thái Tông','Quận Cầu Giấy',0x01,'0904000004','Hà Nội','Lê Thu Hiền','HOME','Phường Dịch Vọng',4),
(4,'24 Bạch Đằng','Quận Hải Châu',0x01,'0905000005','Đà Nẵng','Phạm Quốc Bảo','HOME','Phường Thạch Thang',5);
/*!40000 ALTER TABLE `user_addresses` ENABLE KEYS */;
UNLOCK TABLES;
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;

--
-- Table structure for table `user_behavior_logs`
--

DROP TABLE IF EXISTS `user_behavior_logs`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `user_behavior_logs` (
  `id` bigint(20) NOT NULL AUTO_INCREMENT,
  `action_type` enum('ADD_TO_CART','PURCHASE','SEARCH','VIEW','WISHLIST') NOT NULL,
  `created_at` datetime(6) NOT NULL,
  `guest_session_id` varchar(100) DEFAULT NULL,
  `keyword` varchar(255) DEFAULT NULL,
  `weight` int(11) NOT NULL,
  `product_id` bigint(20) DEFAULT NULL,
  `user_id` bigint(20) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `FK2bhfis7tm3uxsal5s2plw5hv2` (`product_id`),
  KEY `FK8df2ioclts52nwk1wc2pa3nn3` (`user_id`),
  CONSTRAINT `FK2bhfis7tm3uxsal5s2plw5hv2` FOREIGN KEY (`product_id`) REFERENCES `products` (`id`),
  CONSTRAINT `FK8df2ioclts52nwk1wc2pa3nn3` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=136 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `user_behavior_logs`
--

SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
LOCK TABLES `user_behavior_logs` WRITE;
/*!40000 ALTER TABLE `user_behavior_logs` DISABLE KEYS */;
INSERT INTO `user_behavior_logs` VALUES
(76,'ADD_TO_CART','2026-12-03 06:58:48.093176',NULL,NULL,3,59,2),
(77,'PURCHASE','2026-12-03 06:58:48.173171',NULL,NULL,5,59,2),
(78,'ADD_TO_CART','2026-12-03 06:58:48.245160',NULL,NULL,3,58,3),
(79,'PURCHASE','2026-12-03 06:58:48.309150',NULL,NULL,5,58,3),
(80,'ADD_TO_CART','2026-12-03 06:58:48.398159',NULL,NULL,3,57,4),
(81,'PURCHASE','2026-12-03 06:58:48.466153',NULL,NULL,5,57,4),
(82,'ADD_TO_CART','2026-12-03 06:58:48.542165',NULL,NULL,3,56,5),
(83,'PURCHASE','2026-12-03 06:58:48.593167',NULL,NULL,5,56,5),
(84,'ADD_TO_CART','2026-12-03 06:58:48.646154',NULL,NULL,3,55,2),
(85,'PURCHASE','2026-12-03 06:58:48.714187',NULL,NULL,5,55,2),
(86,'ADD_TO_CART','2026-12-03 06:58:48.775323',NULL,NULL,3,54,3),
(87,'PURCHASE','2026-12-03 06:58:48.840307',NULL,NULL,5,54,3),
(88,'ADD_TO_CART','2026-12-03 06:58:48.885307',NULL,NULL,3,53,4),
(89,'PURCHASE','2026-12-03 06:58:48.945324',NULL,NULL,5,53,4),
(90,'ADD_TO_CART','2026-12-03 06:58:48.999322',NULL,NULL,3,52,5),
(91,'PURCHASE','2026-12-03 06:58:49.039310',NULL,NULL,5,52,5),
(92,'ADD_TO_CART','2026-12-03 06:58:49.085321',NULL,NULL,3,51,2),
(93,'PURCHASE','2026-12-03 06:58:49.120321',NULL,NULL,5,51,2),
(94,'ADD_TO_CART','2026-12-03 06:58:49.168321',NULL,NULL,3,50,3),
(95,'PURCHASE','2026-12-03 06:58:49.217091',NULL,NULL,5,50,3),
(96,'ADD_TO_CART','2026-12-03 06:58:49.268532',NULL,NULL,3,49,4),
(97,'PURCHASE','2026-12-03 06:58:49.312829',NULL,NULL,5,49,4),
(98,'ADD_TO_CART','2026-12-03 06:58:49.355827',NULL,NULL,3,48,5),
(99,'PURCHASE','2026-12-03 06:58:49.395832',NULL,NULL,5,48,5),
(100,'ADD_TO_CART','2026-12-03 06:58:49.458814',NULL,NULL,3,47,2),
(101,'PURCHASE','2026-12-03 06:58:49.522821',NULL,NULL,5,47,2),
(102,'ADD_TO_CART','2026-12-03 06:58:49.572812',NULL,NULL,3,46,3),
(103,'PURCHASE','2026-12-03 06:58:49.607813',NULL,NULL,5,46,3),
(104,'ADD_TO_CART','2026-12-03 06:58:49.645825',NULL,NULL,3,45,4),
(105,'PURCHASE','2026-12-03 06:58:49.673825',NULL,NULL,5,45,4),
(106,'ADD_TO_CART','2026-12-03 06:58:49.710853',NULL,NULL,3,44,5),
(107,'PURCHASE','2026-12-03 06:58:49.750461',NULL,NULL,5,44,5),
(108,'ADD_TO_CART','2026-12-03 06:58:49.792461',NULL,NULL,3,43,2),
(109,'PURCHASE','2026-12-03 06:58:49.832448',NULL,NULL,5,43,2),
(110,'ADD_TO_CART','2026-12-03 06:58:49.890851',NULL,NULL,3,42,3),
(111,'PURCHASE','2026-12-03 06:58:49.941950',NULL,NULL,5,42,3),
(112,'ADD_TO_CART','2026-12-03 06:58:49.986953',NULL,NULL,3,41,4),
(113,'PURCHASE','2026-12-03 06:58:50.045957',NULL,NULL,5,41,4),
(114,'ADD_TO_CART','2026-12-03 06:58:50.088944',NULL,NULL,3,40,5),
(115,'PURCHASE','2026-12-03 06:58:50.116011',NULL,NULL,5,40,5),
(116,'ADD_TO_CART','2026-12-03 06:58:50.151617',NULL,NULL,3,39,2),
(117,'PURCHASE','2026-12-03 06:58:50.193058',NULL,NULL,5,39,2),
(118,'ADD_TO_CART','2026-12-03 06:58:50.287817',NULL,NULL,3,38,3),
(119,'PURCHASE','2026-12-03 06:58:50.355660',NULL,NULL,5,38,3),
(120,'ADD_TO_CART','2026-12-03 06:58:50.428706',NULL,NULL,3,37,4),
(121,'PURCHASE','2026-12-03 06:58:50.480923',NULL,NULL,5,37,4),
(122,'ADD_TO_CART','2026-12-03 06:58:50.535824',NULL,NULL,3,36,5),
(123,'PURCHASE','2026-12-03 06:58:50.584878',NULL,NULL,5,36,5),
(124,'ADD_TO_CART','2026-12-03 06:58:50.652433',NULL,NULL,3,35,2),
(125,'PURCHASE','2026-12-03 06:58:50.711770',NULL,NULL,5,35,2),
(126,'ADD_TO_CART','2026-12-03 06:58:50.788505',NULL,NULL,3,34,3),
(127,'PURCHASE','2026-12-03 06:58:50.844554',NULL,NULL,5,34,3),
(128,'ADD_TO_CART','2026-12-03 06:58:50.889675',NULL,NULL,3,33,4),
(129,'PURCHASE','2026-12-03 06:58:50.973039',NULL,NULL,5,33,4),
(130,'ADD_TO_CART','2026-12-03 06:58:51.044028',NULL,NULL,3,32,5),
(131,'PURCHASE','2026-12-03 06:58:51.110036',NULL,NULL,5,32,5),
(132,'ADD_TO_CART','2026-12-03 06:58:51.175029',NULL,NULL,3,59,2),
(133,'PURCHASE','2026-12-03 06:58:51.209027',NULL,NULL,5,59,2),
(134,'ADD_TO_CART','2026-12-03 06:58:51.265023',NULL,NULL,3,58,3),
(135,'PURCHASE','2026-12-03 06:58:51.311830',NULL,NULL,5,58,3);
/*!40000 ALTER TABLE `user_behavior_logs` ENABLE KEYS */;
UNLOCK TABLES;
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;

--
-- Table structure for table `users`
--

DROP TABLE IF EXISTS `users`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `users` (
  `id` bigint(20) NOT NULL AUTO_INCREMENT,
  `avatar_url` varchar(255) DEFAULT NULL,
  `date_of_birth` date DEFAULT NULL,
  `full_name` varchar(255) NOT NULL,
  `gender` enum('FEMALE','MALE','OTHER') DEFAULT NULL,
  `account_id` bigint(20) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `UK1yov8c5ew74vlt8qra6cewq99` (`account_id`),
  CONSTRAINT `FKfm8rm8ks0kgj4fhlmmljkj17x` FOREIGN KEY (`account_id`) REFERENCES `accounts` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=10 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `users`
--

SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
LOCK TABLES `users` WRITE;
/*!40000 ALTER TABLE `users` DISABLE KEYS */;
INSERT INTO `users` VALUES
(1,'/avatars/admin.jpg','1995-05-15','Quản Trị Viên The Sweet Lab','OTHER',1),
(2,'/avatars/user-2.jpg','1998-08-20','Nguyễn Minh Anh','FEMALE',2),
(3,'/avatars/user-3.jpg','1994-03-12','Trần Hoàng Nam','MALE',3),
(4,'/avatars/user-4.jpg','2000-11-02','Lê Thu Hiền','FEMALE',4),
(5,'/avatars/user-5.jpg','1996-07-28','Phạm Quốc Bảo','MALE',5);
/*!40000 ALTER TABLE `users` ENABLE KEYS */;
UNLOCK TABLES;
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;

--
-- Table structure for table `vouchers`
--

DROP TABLE IF EXISTS `vouchers`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `vouchers` (
  `id` bigint(20) NOT NULL AUTO_INCREMENT,
  `code` varchar(255) NOT NULL,
  `discount_type` enum('FIXED_AMOUNT','PERCENTAGE') NOT NULL,
  `discount_value` decimal(15,2) NOT NULL,
  `end_date` datetime(6) NOT NULL,
  `max_discount_amount` decimal(15,2) DEFAULT NULL,
  `min_order_amount` decimal(15,2) DEFAULT NULL,
  `start_date` datetime(6) NOT NULL,
  `title` varchar(255) NOT NULL,
  `usage_limit` int(11) NOT NULL,
  `used_count` int(11) NOT NULL,
  `enabled` tinyint(1) NOT NULL DEFAULT 1,
  PRIMARY KEY (`id`),
  UNIQUE KEY `UK30ftp2biebbvpik8e49wlmady` (`code`)
) ENGINE=InnoDB AUTO_INCREMENT=7 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `vouchers`
--

SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
LOCK TABLES `vouchers` WRITE;
/*!40000 ALTER TABLE `vouchers` DISABLE KEYS */;
INSERT INTO `vouchers` VALUES
(2,'SWEET20K','FIXED_AMOUNT',20000.00,'2026-12-31 23:59:59.000000',NULL,100000.00,'2026-12-01 00:00:00.000000','Giảm 20.000đ cho đơn từ 100.000đ',100,0,1),
(3,'HEALTHY15','PERCENTAGE',15.00,'2026-12-31 23:59:59.000000',50000.00,150000.00,'2026-12-01 00:00:00.000000','Giảm 15% tối đa 50.000đ đơn từ 150k',80,4,1),
(4,'FREESHIP25','FIXED_AMOUNT',25000.00,'2026-12-31 23:59:59.000000',NULL,200000.00,'2026-12-01 00:00:00.000000','Hỗ trợ 25.000đ cho đơn từ 200.000đ',60,1,1),
(5,'KETO10','PERCENTAGE',10.00,'2026-12-31 23:59:59.000000',40000.00,120000.00,'2026-12-01 00:00:00.000000','Ưu đãi 10% dòng Keto & Ít đường',50,0,1),
(6,'VIP50K','FIXED_AMOUNT',50000.00,'2026-12-31 23:59:59.000000',NULL,350000.00,'2026-12-01 00:00:00.000000','Giảm 50.000đ cho đơn từ 350.000đ',30,4,1);
/*!40000 ALTER TABLE `vouchers` ENABLE KEYS */;
UNLOCK TABLES;
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;

--
-- Table structure for table `wish_items`
--

DROP TABLE IF EXISTS `wish_items`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `wish_items` (
  `added_at` datetime(6) NOT NULL,
  `product_id` bigint(20) NOT NULL,
  `user_id` bigint(20) DEFAULT NULL,
  PRIMARY KEY (`product_id`,`user_id`),
  KEY `FKmvue6977na4a3mja9u45wxgib` (`user_id`),
  CONSTRAINT `FKmvue6977na4a3mja9u45wxgib` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`),
  CONSTRAINT `FKsc9m1yfojpqaswy9bbn5jhngu` FOREIGN KEY (`product_id`) REFERENCES `products` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `wish_items`
--

SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
LOCK TABLES `wish_items` WRITE;
/*!40000 ALTER TABLE `wish_items` DISABLE KEYS */;
/*!40000 ALTER TABLE `wish_items` ENABLE KEYS */;
UNLOCK TABLES;
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;

--
-- Dumping routines for database 'the_sweet_lab'
--
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*M!100616 SET NOTE_VERBOSITY=@OLD_NOTE_VERBOSITY */;

-- Dump completed on 2026-12-03  6:59:29

SET FOREIGN_KEY_CHECKS = 1;
