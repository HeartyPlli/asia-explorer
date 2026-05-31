<?php

header("Content-Type: application/json");
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Methods: GET, POST, PUT, DELETE, OPTIONS");
header("Access-Control-Allow-Headers: Content-Type");

if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    http_response_code(200);
    exit;
}

require_once "db.php";
$method = $_SERVER['REQUEST_METHOD'];


//===================================================================================================
// READ: GET all favorites 
//===================================================================================================

if ($method === 'GET') {
    $result = $conn->query("SELECT * FROM favorites ORDER BY added_at DESC");

    $favorites = [];
    while ($row = $result->fetch_assoc()) {
        $favorites[] = $row;
    }

    echo json_encode($favorites);
}

//===================================================================================================
// CREATE: POST a new favorite
//===================================================================================================

elseif ($method === 'POST') {
// Read the JSON body gikan sa  Flutter
    $body = json_decode(file_get_contents("php://input"), true);

    $name       = $body['name']       ?? '';
    $capital    = $body['capital']    ?? '';
    $population = $body['population'] ?? 0;
    $flag_url   = $body['flag_url']   ?? '';

// Insert sa database
    $stmt = $conn->prepare(
        "INSERT INTO favorites (name, capital, population, flag_url) VALUES (?, ?, ?, ?)"
    );
    $stmt->bind_param("ssis", $name, $capital, $population, $flag_url);

    if ($stmt->execute()) {
        http_response_code(201); 
        echo json_encode(["message" => "Added to favorites!^!", "id" => $conn->insert_id]);
    } else {
        echo json_encode(["error" => "Failed to add favorite T^T."]);
    }
}

//===================================================================================================
//UPDATE: PUT an existing favorite 
//===================================================================================================

elseif ($method === 'PUT') {

    $id   = $_GET['id'] ?? 0;
    $body = json_decode(file_get_contents("php://input"), true);

    $name       = $body['name']       ?? '';
    $capital    = $body['capital']    ?? '';
    $population = $body['population'] ?? 0;
    $flag_url   = $body['flag_url']   ?? '';

    $stmt = $conn->prepare(
        "UPDATE favorites SET name=?, capital=?, population=?, flag_url=? WHERE id=?"
    );
    $stmt->bind_param("ssisi", $name, $capital, $population, $flag_url, $id);

    if ($stmt->execute()) {
        echo json_encode(["message" => "Favorite updated ^~^!!"]);
    } else {
        echo json_encode(["error" => "Failed to update T^T."]);
    }
}

//===================================================================================================
// DELETE: Remove a favorite
//===================================================================================================

elseif ($method === 'DELETE') {

    $id = $_GET['id'] ?? 0;

    $stmt = $conn->prepare("DELETE FROM favorites WHERE id=?");
    $stmt->bind_param("i", $id);

    if ($stmt->execute()) {
        echo json_encode(["message" => "Removed from favorites *o* !!"]);
    } else {
        echo json_encode(["error" => "Failed to delete T^T."]);
    }
}


$conn->close();
?>
