-- MySQL dump 10.13  Distrib 8.0.38, for macos14 (x86_64)
--
-- Host: 127.0.0.1    Database: focusflowdb
-- ------------------------------------------------------
-- Server version	8.0.38

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!50503 SET NAMES utf8 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;

--
-- Table structure for table `Users`
--

DROP TABLE IF EXISTS `Users`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `Users` (
  `user_ID` int NOT NULL AUTO_INCREMENT,
  `Email` varchar(255) NOT NULL,
  `Password` varchar(255) NOT NULL,
  `Username` varchar(50) NOT NULL,
  `CreatedAt` datetime DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`user_ID`),
  UNIQUE KEY `Email` (`Email`),
  UNIQUE KEY `Username` (`Username`)
) ENGINE=InnoDB AUTO_INCREMENT=33 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `Users`
--

LOCK TABLES `Users` WRITE;
/*!40000 ALTER TABLE `Users` DISABLE KEYS */;
INSERT INTO `Users` VALUES (1,'example@example.com','hashedpassword123','exampleuser','2024-09-12 21:12:55'),(4,'examplee@example.com','pbkdf2:sha256:600000$ZqoqKEkpEP0KxpAc$5602dd356be847453e2d76f5196f91c486b94aa3fd07c53d8f6724dd842f647e','exampleuser2','2024-09-12 21:51:02'),(5,'examplee1@example.com','pbkdf2:sha256:600000$UrYGuALklNGnF4MG$c984fa549a1669003285e2343c6cdfb63b1cd734880c07b75757b4777ea903a7','exampleuser3','2024-09-12 21:51:17'),(6,'Leahliang30@gmail.com','pbkdf2:sha256:600000$o3QzvLlmP98aczXm$d67b9343721fd42585cc71bd858eb230945df10cda1553f2e5fb9251fdc77ffa','Leah','2024-09-13 21:33:56'),(9,'Lsdkfjsldfj@gmail.com','pbkdf2:sha256:600000$CXY2l7o3YnC0DiDE$62f079e34999b14b588fe3454da62e4eb9b11178b3e1f0ddd73489574bf15763','Helen','2024-09-13 21:35:45'),(10,'25llian@gmail.com','pbkdf2:sha256:600000$sLEz5dpMcXKvDTnb$3bf2f60e3a2e40c92447f77dc50acb909c8a7684ca99bb5ef14367766f04d7c6','L3ahl1ang','2024-09-14 22:45:56'),(11,'examples@example.com','pbkdf2:sha256:600000$PVZceD2Wl3KZB3r2$b8613105bff1aee92dcf872a18f1b9e0c939c999488e30cf56d1c9a0d890a739','exampleuserr','2024-09-19 21:15:43'),(12,'john.doe@example.com','pbkdf2:sha256:600000$jZUq0Ujy4yomdiSR$43c05bc81a8750ffd9a984fb3b5bb92eecc49f01c669a98daca68a62dcd304b4','JohnDoe','2024-09-19 21:26:45'),(13,'jane.doe@example.com','pbkdf2:sha256:600000$abuXnQLQdUg0RV2N$35e4cd030748039e718ea777ab7f3fea673ad5df90ac046c1b1e43aa2af23803','JaneDoe','2024-09-19 21:34:12'),(15,'Lksdfj@gmail.com','pbkdf2:sha256:600000$14XyJx1OHjH7AC7g$cf7b53d9fc7bd7f1efde3a8d4196dc2953b3236d426758577afbf2ebd2f4d88a','Leah4','2024-10-03 12:08:30'),(16,'testuser@example.com','pbkdf2:sha256:600000$WDzLnjFLzSmz2xfO$d0fd995947978d4b50938576f40b78565730e8f1632190ed0c91ea5dc6c6900f','testuser','2024-10-03 12:28:50'),(18,'example@exammmple.com','pbkdf2:sha256:600000$y2A5xuL96gsaIOfp$9eaa29514cd605fd9abfb2fe57f5be24baa55e5e4db58f516b2b98a49d145678','example_uuser','2024-11-23 13:02:26'),(19,'Doose@gmail.com','pbkdf2:sha256:600000$a70s9kERSjjLEQWh$b22fcf7a8aaf92152045d73a8ecfbbfd87b8677b1c692069d984a82a5af3e873','Doosie','2024-11-23 13:50:22'),(20,'Leah293847@gmail.com','pbkdf2:sha256:600000$XuWKPhhg6zkWL85O$96fd6c55a24a361257bcc920dba76d6feca0779610594f45d6a001399d9ae08f','Leah1235','2024-12-12 10:13:40'),(21,'Macie123@gmail.com','pbkdf2:sha256:600000$zMcGsNpiAOXGWqfY$782c82d10547a85fce571b0d7b14558733d3a324def980ce459a412720148a80','Macie123','2024-12-16 09:24:16'),(22,'Lanaliang20@gmail.com','pbkdf2:sha256:600000$fNlfzklVlHRqHAgU$b716a08219b9d3ba08dc901d9503c45085bd0a4b08ed2547a41661d358ee3316','Lanal123','2024-12-16 09:31:09'),(26,'Hello@gmail.com','pbkdf2:sha256:600000$jOrTeWZMvhFEorEI$dd691a789027ee860d8ba22268a8569ff4ef908e2ec2b22a0b3ee0573339827d','Hello','2024-12-16 09:33:07'),(30,'test@example.com','pbkdf2:sha256:600000$7Zu9GDi56QFBYXdi$2310caa2572f018aba39038e018f115bae3b8545542de1d57493b08db2984ac8','testusers','2024-12-16 09:40:10'),(31,'Leah123@gmail.com','pbkdf2:sha256:600000$t46bITkrbWiQa1TZ$9108d5c6b7d7223d89dcfd943372705f77ab536570c6335bf4e3610622c670bd','Leahtest','2024-12-16 09:43:58'),(32,'TestuserIA@gmail.com','pbkdf2:sha256:600000$S2Lc34UgRP1yqaUx$c88a8cee38321189c8e8f5c8c62fed06e44327b951caa3351566c14defc134b2','Testuser ','2025-01-29 14:27:36');
/*!40000 ALTER TABLE `Users` ENABLE KEYS */;
UNLOCK TABLES;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed on 2025-01-30 10:35:19
