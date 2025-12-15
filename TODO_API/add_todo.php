<?php
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Methods: GET, POST, PUT, DELETE, OPTIONS");
header("Access-Control-Allow-Headers: Content-Type");

include 'koneksi.php';

$todoText = $_POST['todoText'] ?? '';

if ($todoText == '') {
    echo json_encode(["status" => "error"]);
    exit;
}

$stmt = $conn->prepare(
    "INSERT INTO todos (todoText, isDone) VALUES (?, 0)"
);
$stmt->bind_param("s", $todoText);
$stmt->execute();

echo json_encode(["status" => "success"]);
