$root = "D:\birthday_web\birthday_ruchita"
$port = 8080
$mime = @{
    ".html"="text/html; charset=utf-8"; ".htm"="text/html; charset=utf-8";
    ".css"="text/css; charset=utf-8"; ".js"="application/javascript; charset=utf-8";
    ".json"="application/json; charset=utf-8"; ".svg"="image/svg+xml";
    ".png"="image/png";     ".jpg"="image/jpeg"; ".jpeg"="image/jpeg"; ".jfif"="image/jpeg"; ".gif"="image/gif";
    ".webp"="image/webp"; ".ico"="image/x-icon"; ".mp4"="video/mp4"; ".webm"="video/webm";
    ".mp3"="audio/mpeg"; ".wav"="audio/wav"; ".woff"="font/woff"; ".woff2"="font/woff2";
    ".ttf"="font/ttf"; ".otf"="font/otf"
}
$listener = New-Object System.Net.HttpListener
$listener.Prefixes.Add("http://localhost:$port/")
$listener.Start()
Write-Host "Serving $root at http://localhost:$port/"
while ($listener.IsListening) {
    $ctx = $listener.GetContext()
    $req = $ctx.Request
    $res = $ctx.Response
    $path = $req.Url.LocalPath
    if ($path -eq "/") { $path = "/index.html" }
    $file = Join-Path $root $path.TrimStart('/')
    $file = $file -replace '/', '\'
    if (Test-Path $file -PathType Leaf) {
        $ext = [System.IO.Path]::GetExtension($file).ToLower()
        $res.ContentType = if ($mime.ContainsKey($ext)) { $mime[$ext] } else { "application/octet-stream" }
        $bytes = [System.IO.File]::ReadAllBytes($file)
        $res.OutputStream.Write($bytes, 0, $bytes.Length)
    } else {
        $res.StatusCode = 404
        $b = [System.Text.Encoding]::UTF8.GetBytes("404 Not Found: $path")
        $res.OutputStream.Write($b, 0, $b.Length)
    }
    $res.OutputStream.Close()
}
