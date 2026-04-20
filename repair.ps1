$files = @('1','2','3','4','5','6','7','8','9','10','11','12','13','14','15','16','m2exp','m3exp')
$correctScript = Get-Content "c:\Users\ASUS\OneDrive\Desktop\skilizee\CAFEEE\lightbox_correct.txt" -Raw

foreach ($f in $files) {
    echo "Processing $f"
    $path = Join-Path "c:\Users\ASUS\OneDrive\Desktop\skilizee\CAFEEE" "$f.html"
    $content = Get-Content $path -Raw
    
    # regex match for the broken block
    $content = $content -replace '(?s)<!-- LIGHTBOX & IFRAME FIX SCRIPT -->\s*<script>.*?</script>', $correctScript
    
    Set-Content $path $content -NoNewline
}
