<?php
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Methods: GET, POST, PUT, DELETE, OPTIONS");
header("Access-Control-Allow-Headers: Content-Type");

include 'koneksi.php';

$id = $_POST['id'] ?? 0;
$isDone = $_POST['isDone'] ?? 0;

$stmt = $conn->prepare(
    "UPDATE todos SET isDone=? WHERE id=?"
);
$stmt->bind_param("ii", $isDone, $id);
$stmt->execute();

echo json_encode(["status" => "success"]);
