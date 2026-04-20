$files = @('1','2','3','4','5','6','7','8','9','10','11','12','13','14','15','16','m2exp','m3exp')

$iframeCss = @'
    /* === RESPONSIVE VIDEO STYLES (Desktop + Mobile) === */
    iframe {
        display: block;
        margin-left: auto !important;
        margin-right: auto !important;
        margin-top: 2rem;
        margin-bottom: 2rem;
        border: 4px solid rgba(251, 191, 36, 0.6);
        border-radius: 16px;
        box-shadow: 0 10px 30px rgba(0, 0, 0, 0.4);
        max-width: 100%;
        background: #000;
    }
    iframe.yt-short {
        width: 260px;
        height: 462px;
    }
    iframe.yt-standard {
        width: 700px;
        height: 394px;
    }
'@

$mobileCssAddon = @'
        /* VIDEO MOBILE OVERRIDE */
        iframe.yt-standard {
            width: 95% !important;
            height: 240px !important;
        }
        iframe.yt-short {
            width: 260px !important;
            height: 460px !important;
        }
        html, body {
            overflow-x: hidden !important;
            width: 100vw !important;
        }
'@

foreach ($f in $files) {
    $path = Join-Path "c:\Users\ASUS\OneDrive\Desktop\skilizee\CAFEEE" "$f.html"
    $content = Get-Content $path -Raw

    # 1. Remove old video-container/video-wrapper CSS blocks (leave empty lines)
    $content = $content -replace '(?s)/\* === RESPONSIVE VIDEO STYLES.*?iframe\.yt-standard\s*\{[^}]*\}', ''

    # 2. Add new iframe CSS before the RESPONSIVE MOBILE media query
    if ($content -notmatch 'RESPONSIVE VIDEO STYLES') {
        $content = $content -replace '(/\* RESPONSIVE MOBILE \*/)', ($iframeCss + "`n`n    `$1")
    }

    # 3. Add mobile video override inside existing @media block
    if ($content -notmatch 'VIDEO MOBILE OVERRIDE') {
        $content = $content -replace '(@media \(max-width: 768px\) \{)', ("`$1`n$mobileCssAddon")
    }

    # 4. Add class="yt-standard" to YouTube iframes that don't have it
    $content = $content -replace '<iframe([^>]*?)src="https://(www\.)?youtube\.com/embed/([^"]*)"([^>]*?)>', {
        $match = $_.Value
        if ($match -notmatch 'class=') {
            $match -replace '<iframe', '<iframe class="yt-standard"'
        } elseif ($match -notmatch 'yt-standard|yt-short') {
            $match -replace 'class="([^"]*)"', 'class="$1 yt-standard"'
        } else {
            $match
        }
    }

    # 5. Add class="yt-standard" to Sketchfab/other iframes
    $content = $content -replace '<iframe([^>]*?)src="https://sketchfab\.com([^"]*)"([^>]*?)>', {
        $match = $_.Value
        if ($match -notmatch 'class=') {
            $match -replace '<iframe', '<iframe class="yt-standard"'
        } elseif ($match -notmatch 'yt-standard|yt-short') {
            $match -replace 'class="([^"]*)"', 'class="$1 yt-standard"'
        } else {
            $match
        }
    }

    Set-Content $path $content -NoNewline
    Write-Host "Patched: $f.html"
}

Write-Host "`nDone!"
