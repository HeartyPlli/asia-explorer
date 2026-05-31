<?php

$host = "localhost";  
$db   = "asia_explorer"; 
$user = "root";       
$pass = "";           

//=========================================================================
// Connect to MySQL
//=========================================================================
$conn = new mysqli($host, $user, $pass, $db);


if ($conn->connect_error) {
    die(json_encode(["error" => "T^T Cannot connect to database: " . $conn->connect_error]));
}

?>
