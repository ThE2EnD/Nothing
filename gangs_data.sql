-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Host: 127.0.0.1
-- Generation Time: Dec 25, 2026 at 08:33 AM
-- Server version: 10.4.32-MariaDB
-- PHP Version: 8.2.12

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Database: `rlrp`
--

-- --------------------------------------------------------

--
-- Table structure for table `gangs_data`
--

CREATE TABLE `gangs_data` (
  `ID` int(11) NOT NULL,
  `gang_name` varchar(254) DEFAULT NULL,
  `blip` varchar(254) DEFAULT NULL,
  `search` tinyint(1) DEFAULT 0,
  `bulletproof` int(100) DEFAULT 0,
  `access` int(1) NOT NULL DEFAULT 1,
  `armory` varchar(254) DEFAULT NULL,
  `craft` text DEFAULT NULL,
  `locker` varchar(254) DEFAULT NULL,
  `boss` varchar(254) DEFAULT NULL,
  `vehicles` varchar(254) DEFAULT NULL,
  `veh` varchar(254) DEFAULT NULL,
  `vehprop` longtext DEFAULT NULL,
  `vehdel` varchar(254) DEFAULT NULL,
  `vehspawn` varchar(254) DEFAULT NULL,
  `expire_time` date DEFAULT NULL,
  `webhook` longtext DEFAULT NULL,
  `logo` longtext CHARACTER SET utf8 COLLATE utf8_persian_ci NOT NULL DEFAULT 'defaultlogo',
  `gps` int(11) DEFAULT 0,
  `gangsblip` int(11) DEFAULT 0,
  `slot` int(255) DEFAULT 10,
  `logpower` int(11) DEFAULT 0,
  `invite_access` int(11) DEFAULT 6,
  `armory_access` int(11) DEFAULT 2,
  `craft_access` int NOT NULL DEFAULT 2,
  `garage_access` int(11) DEFAULT 1,
  `vest_access` int(11) DEFAULT 1,
  `blip_sprite` int(255) DEFAULT 378,
  `gps_color` int(255) DEFAULT 1,
  `blip_color` int(255) DEFAULT 76,
  `garage_limit` int(100) DEFAULT 10,
  `price` int(255) DEFAULT 8000,
  `xp` int(11) DEFAULT 0,
  `rank` int(11) DEFAULT 0
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `gangs_data`
--

INSERT INTO `gangs_data` (`ID`, `gang_name`, `blip`, `search`, `bulletproof`, `access`, `armory`, `locker`, `boss`, `vehicles`, `veh`, `vehprop`, `vehdel`, `vehspawn`, `expire_time`, `webhook`, `logo`, `gps`, `gangsblip`, `slot`, `logpower`, `invite_access`, `armory_access`, `garage_access`, `vest_access`, `blip_sprite`, `gps_color`, `blip_color`, `garage_limit`, `price`, `xp`, `rank`) VALUES
(47, 'Mafia', '{\"x\":-1496.614013671875,\"y\":127.74993896484375,\"z\":56.1680679321289}', 1, 100, 1, '{\"x\":-1519.142822265625,\"y\":115.5152359008789,\"z\":49.05247497558594}', '{\"x\":-1531.581298828125,\"y\":142.62802124023438,\"z\":54.6681022644043}', '{\"x\":-1496.614013671875,\"y\":127.74993896484375,\"z\":54.6680679321289}', '[]', '{\"x\":-1536.0675048828126,\"y\":98.00538635253906,\"z\":55.77615737915039}', '[]', '{\"x\":-1526.277587890625,\"y\":92.1102066040039,\"z\":55.54655075073242}', '{\"x\":-1526.287353515625,\"y\":92.1113052368164,\"z\":56.54631805419922,\"a\":232.0423126220703}', '2027-01-20', NULL, 'defaultlogo', 1, 0, 30, 1, 4, 3, 1, 1, 378, 1, 76, 10, 8000, 0, 0),
(49, 'GroveStreet', '{\"x\":101.89826965332031,\"y\":-1938.7813720703126,\"z\":21.30372238159179}', 1, 100, 1, '{\"x\":78.36305236816406,\"y\":-1974.880126953125,\"z\":19.91507339477539}', '{\"x\":76.94306945800781,\"y\":-1972.30078125,\"z\":19.77063751220703}', '{\"x\":75.57965850830078,\"y\":-1970.220703125,\"z\":20.12674713134765}', '[]', '{\"x\":84.89183044433594,\"y\":-1967.2774658203126,\"z\":19.74748229980468}', '[]', '{\"x\":87.98196411132813,\"y\":-1968.5023193359376,\"z\":19.74746704101562}', '{\"a\":307.50616455078127,\"x\":87.98196411132813,\"y\":-1968.5023193359376,\"z\":20.74746704101562}', '2023-04-01', NULL, 'defaultlogo', 1, 0, 30, 0, 6, 2, 1, 1, 378, 1, 76, 10, 8000, 0, 0),
(50, 'Staff', '{\"z\":326.675537109375,\"y\":-823.9803466796875,\"x\":-73.5939712524414}', 1, 100, 1, '{\"z\":320.2867431640625,\"x\":-63.62348556518555,\"y\":-813.649169921875}', '{\"z\":320.28729248046877,\"x\":-62.44554901123047,\"y\":-820.2213745117188}', '{\"z\":320.2045593261719,\"x\":-64.46598815917969,\"y\":-826.3919677734375}', '[]', '{\"z\":325.1751403808594,\"x\":-79.69971466064453,\"y\":-824.6907348632813}', '[]', '{\"z\":325.1755065917969,\"x\":-75.56681823730469,\"y\":-819.7548217773438}', '{\"z\":326.1755065917969,\"y\":-819.7548217773438,\"x\":-75.56681823730469,\"a\":160.42002868652345}', '2023-06-11', NULL, 'defaultlogo', 0, 0, 10, 0, 5, 1, 1, 1, 13, 1, 76, 10, 8000, 0, 0),
(51, 'PoKo', '{\"z\":235.8322296142578,\"y\":993.4749755859375,\"x\":-119.31111907958985}', 1, 100, 1, '{\"z\":234.75697326660157,\"y\":987.9263916015625,\"x\":-97.2413558959961}', '{\"z\":234.75686645507813,\"y\":975.6891479492188,\"x\":-104.34239196777344}', '{\"z\":234.75381469726563,\"y\":985.8740234375,\"x\":-113.62841796875}', '[]', '{\"z\":234.75941467285157,\"y\":1000.2257690429688,\"x\":-111.76814270019531}', '[]', '{\"z\":234.73211669921876,\"y\":1005.1004638671875,\"x\":-127.00891876220703}', '{\"z\":235.73211669921876,\"y\":1005.1004638671875,\"x\":-127.00891876220703,\"a\":207.63377380371095}', '2023-04-02', NULL, 'defaultlogo', 1, 0, 10, 1, 5, 3, 2, 1, 267, 1, 1, 10, 8000, 0, 0),
(52, 'Bahama', '{\"x\":-1376.2052001953126,\"y\":-600.73193359375,\"z\":31.21832084655761}', 1, 100, 1, '{\"x\":-1394.1094970703126,\"y\":-628.025634765625,\"z\":30.1326847076416}', '{\"x\":-1369.305419921875,\"y\":-610.81640625,\"z\":29.23651123046875}', '{\"x\":-1366.6702880859376,\"y\":-625.2001342773438,\"z\":29.32540702819824}', '[]', '{\"x\":-1391.51220703125,\"y\":-637.8338623046875,\"z\":27.69593429565429}', '[]', '{\"x\":-1400.156005859375,\"y\":-640.3436889648438,\"z\":27.67358779907226}', '{\"y\":-640.3436889648438,\"x\":-1400.156005859375,\"a\":121.62784576416016,\"z\":28.67358779907226}', '2023-04-03', NULL, 'defaultlogo', 1, 0, 20, 1, 6, 2, 1, 1, 378, 1, 76, 10, 8000, 0, 0),
(55, 'Edmir', '{\"x\":-1974.8751220703126,\"y\":623.1231079101563,\"z\":123.03626251220703}', 0, 0, 1, '{\"x\":-1992.232421875,\"y\":630.5759887695313,\"z\":121.54158782958985}', '{\"x\":-1992.9688720703126,\"y\":644.21142578125,\"z\":121.53633880615235}', '{\"x\":-1988.646484375,\"y\":644.7391357421875,\"z\":121.53633880615235}', '[]', '{\"x\":-1978.900146484375,\"y\":621.0398559570313,\"z\":121.53618621826172}', '[]', '{\"x\":-1972.294189453125,\"y\":622.135498046875,\"z\":121.18392944335938}', '{\"y\":621.7088012695313,\"x\":-1970.916015625,\"a\":68.36466979980469,\"z\":122.03050994873047}', '2027-02-12', NULL, 'defaultlogo', 1, 0, 10, 0, 6, 2, 1, 1, 378, 1, 76, 10, 8000, 0, 0),
(56, 'David', NULL, 0, 0, 1, NULL, NULL, NULL, '[]', NULL, '[]', NULL, NULL, '2027-01-23', NULL, 'defaultlogo', 0, 0, 10, 0, 6, 2, 1, 1, 378, 1, 76, 10, 8000, 0, 0);

--
-- Indexes for dumped tables
--

--
-- Indexes for table `gangs_data`
--
ALTER TABLE `gangs_data`
  ADD PRIMARY KEY (`ID`);

--
-- AUTO_INCREMENT for dumped tables
--

--
-- AUTO_INCREMENT for table `gangs_data`
--
ALTER TABLE `gangs_data`
  MODIFY `ID` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=57;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
