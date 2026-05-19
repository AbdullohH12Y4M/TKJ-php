<?php
header("Content-Type: application/json");
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Methods: GET, POST, DELETE, OPTIONS");
header("Access-Control-Allow-Headers: Content-Type");

$db_file = 'database.sqlite';
$upload_dir = 'uploads/';

try {
    $pdo = new PDO("sqlite:$db_file");
    $pdo->setAttribute(PDO::ATTR_ERRMODE, PDO::ERRMODE_EXCEPTION);

    // Create table if not exists
    $pdo->exec("CREATE TABLE IF NOT EXISTS items (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        image_url TEXT
    )");
} catch (PDOException $e) {
    die(json_encode(["error" => $e->getMessage()]));
}

$method = $_SERVER['REQUEST_METHOD'];

// Handle GET: List all items
if ($method === 'GET') {
    $stmt = $pdo->query("SELECT * FROM items ORDER BY id DESC");
    echo json_encode($stmt->fetchAll(PDO::FETCH_ASSOC));
}

// Handle POST: Create item
elseif ($method === 'POST') {
    $name = $_POST['name'] ?? null;
    $image_url = null;

    if (!$name) {
        http_response_code(400);
        echo json_encode(["error" => "Name is required"]);
        exit;
    }

    if (isset($_FILES['image']) && $_FILES['image']['error'] === UPLOAD_ERR_OK) {
        if (!is_dir($upload_dir)) mkdir($upload_dir, 0777, true);
        
        $filename = time() . '_' . basename($_FILES['image']['name']);
        $target_file = $upload_dir . $filename;
        
        if (move_uploaded_file($_FILES['image']['tmp_name'], $target_file)) {
            $image_url = '/' . $target_file;
        }
    }

    $stmt = $pdo->prepare("INSERT INTO items (name, image_url) VALUES (?, ?)");
    $stmt->execute([$name, $image_url]);
    
    echo json_encode([
        "id" => $pdo->lastInsertId(),
        "name" => $name,
        "image_url" => $image_url
    ]);
}

// Handle DELETE: Remove item
elseif ($method === 'DELETE') {
    $id = $_GET['id'] ?? null;
    
    if (!$id) {
        http_response_code(400);
        echo json_encode(["error" => "ID is required"]);
        exit;
    }

    // Get image path to delete file
    $stmt = $pdo->prepare("SELECT image_url FROM items WHERE id = ?");
    $stmt->execute([$id]);
    $item = $stmt->fetch(PDO::FETCH_ASSOC);

    if ($item && $item['image_url']) {
        $file_path = __DIR__ . $item['image_url'];
        if (file_exists($file_path)) unlink($file_path);
    }

    $stmt = $pdo->prepare("DELETE FROM items WHERE id = ?");
    $stmt->execute([$id]);

    echo json_encode(["message" => "Deleted successfully", "id" => $id]);
}

// Handle OPTIONS (Preflight)
elseif ($method === 'OPTIONS') {
    http_response_code(200);
    exit;
}
?>
