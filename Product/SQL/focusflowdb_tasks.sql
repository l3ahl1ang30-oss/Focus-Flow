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
-- Table structure for table `tasks`
--

DROP TABLE IF EXISTS `tasks`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `tasks` (
  `task_ID` int NOT NULL AUTO_INCREMENT,
  `Title` varchar(255) DEFAULT NULL,
  `Description` text,
  `Date` date DEFAULT NULL,
  `IsCompleted` tinyint(1) DEFAULT NULL,
  `user_ID` int DEFAULT NULL,
  PRIMARY KEY (`task_ID`),
  KEY `fk_tasks_user` (`user_ID`),
  CONSTRAINT `fk_tasks_user` FOREIGN KEY (`user_ID`) REFERENCES `users` (`user_ID`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=50 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `tasks`
--

LOCK TABLES `tasks` WRITE;
/*!40000 ALTER TABLE `tasks` DISABLE KEYS */;
INSERT INTO `tasks` VALUES (1,'Complete Assignment','Finish the math assignment by end of the day.','2024-09-15',0,NULL),(2,'Finish Assignment','Complete the math homework','2024-09-30',0,NULL),(3,'homework','Complete the math homework','2024-09-30',0,NULL),(4,'Complete project','Work on the final project report','2024-11-25',0,1),(6,'Homework','Chapter 2','2024-11-23',0,1),(19,'Hello','Homework','2567-12-16',0,31),(20,'Hello','Homework','2567-12-16',0,31),(21,'Math homework','Chapter 2','2567-12-16',0,31),(22,'Com sci','IA','2567-12-16',0,31),(23,'Hello','Hi','2567-12-16',0,31),(24,'Test Task','This is a test task','2024-12-16',0,31),(25,'Hi','Hi','2567-12-16',0,31),(26,'Hi','Hi','2024-12-16',1,31),(27,'Testing','Test','2024-12-16',1,31),(28,'Testing','Test','2024-12-16',1,31),(29,'Hi','Test','2024-12-16',0,31),(30,'Finish homework','Math chapter 2','2024-12-19',0,31),(31,'Hi','Hello','2025-01-18',NULL,31),(32,'Jlkjlkj','Killjoy;iugiy','2025-01-21',0,31),(34,'Aldridge','','2025-01-24',NULL,31),(36,';ksdfksjf','','2025-01-24',NULL,31),(37,'Hello','','2025-01-24',NULL,31),(38,'Lsdkjflkjsd','','2025-01-24',NULL,31),(39,'Lksjdflksfj','','2025-01-24',NULL,31),(40,'Lksjdflksfj','','2025-01-24',NULL,31),(41,'Hello','','2025-01-24',0,31),(44,'Hello','','2025-01-26',1,31),(49,'Review for physics summarize','Topic E','2025-01-30',0,32);
/*!40000 ALTER TABLE `tasks` ENABLE KEYS */;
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
