param([string]$Query = "", [switch]$GlitchesOnly)
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
$ua = "Mozilla/5.0 (Windows NT 10.0; Win64; x64)"
$glitchRx = '(?i)\b(price\s*error|pricing\s*mistake|glitch|cart\s*bug|misprice|100%\s*off|free\s*after|clearance)\b'
$discRx   = '(?i)(\d{2,3})%\s*(off|discount)'
$priceRx  = '(\$|\£|\€|R)\s?[\d,]+(\.\d{2})?'
$deals    = [System.Collections.Generic.List[PSCustomObject]]::new()

$subs = @("deals", "buildapcsales", "frugalmalefashion", "consoledeals", "GameDeals")
foreach ($s in $subs) {
    try {
        $r = Invoke-RestMethod "https://www.reddit.com/r/$s/new.json?limit=30" -Headers @{ "User-Agent" = $ua } -TimeoutSec 5
        foreach ($c in $r.data.children) {
            $p = $c.data
            $t = [System.Net.WebUtility]::HtmlDecode($p.title)
            $d = if ($t -match $discRx) { [int]$Matches[1] } else { 0 }
            $deals.Add([PSCustomObject]@{
                Source   = "r/$s"
                Price    = if ($t -match $priceRx) { $Matches[0] } else { "Check Link" }
                Discount = if ($d -gt 0) { "$d%" } else { "-" }
                Glitch   = ($t -match $glitchRx) -or ($d -ge 70)
                Title    = $t
                URL      = if ($p.url -match '^http') { $p.url } else { "https://reddit.com" + $p.permalink }
            })
        }
    } catch {}
}

$feeds = @(
    @{ Name = "Slickdeals"; URL = "https://slickdeals.net/newsearch.php?mode=frontpage&searcharea=deals&searchin=first&rss=1" },
    @{ Name = "Slickdeals Pop"; URL = "https://slickdeals.net/newsearch.php?mode=popdeals&searcharea=deals&searchin=first&rss=1" },
    @{ Name = "OzBargain"; URL = "https://www.ozbargain.com.au/deals/feed" },
    @{ Name = "HotUKDeals"; URL = "https://www.hotukdeals.com/rss/new" }
)
foreach ($f in $feeds) {
    try {
        $x = Invoke-RestMethod $f.URL -Headers @{ "User-Agent" = $ua } -TimeoutSec 5
        foreach ($i in $x.rss.channel.item) {
            $t = [System.Net.WebUtility]::HtmlDecode($i.title)
            $d = if ($t -match $discRx) { [int]$Matches[1] } else { 0 }
            $deals.Add([PSCustomObject]@{
                Source   = $f.Name
                Price    = if ($t -match $priceRx) { $Matches[0] } else { "Check Link" }
                Discount = if ($d -gt 0) { "$d%" } else { "-" }
                Glitch   = ($t -match $glitchRx) -or ($d -ge 70)
                Title    = $t
                URL      = $i.link
            })
        }
    } catch {}
}

$out = $deals
if ($Query) { $out = $out | Where-Object { $_.Title -like "*$Query*" } }
if ($GlitchesOnly) { $out = $out | Where-Object { $_.Glitch } }
$out | Sort-Object Glitch -Descending | Select-Object -First 30 | ConvertTo-Json -Compress
