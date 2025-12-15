<?php
header("Access-Control-Allow-Origin: *");
header("Content-Type: application/json");

$conn = new mysqli("localhost", "root", "", "todo_app");

if ($conn->connect_error) {
    echo json_encode(["status" => "error"]);
    exit;
}
?>
