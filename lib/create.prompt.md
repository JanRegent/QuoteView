Zadání: Vytvoření Read-Only Flutter Web aplikace quoteview
Vytvoř kompletní, čistou Flutter Web aplikaci quoteview určenou pro prohlížení a filtrování citátů z PostgreSQL databáze (Neon) přes REST RPC endpoint. Aplikace je striktně Read-Only (žádná editace, mazání ani přidávání záznamů).
1. Technologický stack a balíčky
Použij pouze balíčky: flutter, signals_flutter (pro veškerý state management) a http (pro komunikaci s API).
Nepoužívej dart:io ani žádné nativní desktop/mobile balíčky.
2. Konfigurace (URL a Token ve složce web/)
Konfiguraci (apiUrl a apiKey) načti za běhu ze souboru web/config.json (přes http.get(Uri.parse('config.json')) při startu aplikace v main.dart), aby šlo URL a token změnit na intranetovém serveru přímo ve složce web/ bez nutnosti znovu kompilovat aplikaci.
Vytvoř ukázkový web/config.json:
json
{
  "apiUrl": "https://<vas-projekt>.apirest.neon.tech/neondb/rest/v1/rpc/search_sheetrows",
  "apiKey": "<vas-read-only-jwt-token>"
}
Při použití kódu buďte obezřetní.
Přidej web/config.json do .gitignore a vytvoř web/config.example.json.
3. Datový model (lib/sheetrow_model.dart)
Vytvoř imutabilní třídu SheetRow s tovární metodou SheetRow.fromMap(Map<String, dynamic> map) pro pole:
rowkey (String)
quote (String)
author (String)
book (String)
tags (String)
stars (String)
favorite (String)
4. State Management (lib/quote_view_controller.dart)
Implementuj QuoteViewController s využitím signals_flutter:
Stavové signály:
visibleRows = listSignal<SheetRow>()
totalMatchedCount = signal<int>(0)
isLoading = signal<bool>(false)
errorMessage = signal<String?>(null)
Filtrační signály (sloupcové filtry):
filterRowkey = signal<String>('')
filterQuote = signal<String>('')
filterAuthor = signal<String>('')
filterBook = signal<String>('')
filterTags = signal<String>('')
filterStars = signal<String>('')
filterFavorite = signal<String>('')
Odvozený (computed) signál:
hasActiveFilters = computed<bool>(() => ...) – vrací true, pokud má alespoň jeden ze sedmi filtračních signálů po .trim() neprázdnou hodnotu (isNotEmpty), jinak false.
Chování dotazování:
Nepoužívej žádné automatické vyhledávání při psaní ani debounce timer.
Metoda searchImmediate():
Pokud je hasActiveFilters.value == false, metodu okamžitě ukonči (return;) – nikdy neposílej prázdný dotaz do databáze.
Sestav JSON mapu pouze z neprázdných (po .trim()) sloupcových filtrů a odešle HTTP POST dotaz. Volá se při kliknutí na tlačítko Search v AppBaru nebo při stisku Enter v jakémkoliv filtračním poli.
Metoda resetFilters(): vymaže všechny filtrační signály (včetně TextEditingControllerů v UI), vyčistí visibleRows.value = [], nastaví totalMatchedCount.value = 0 a errorMessage.value = null (nevolá dotaz do DB).
Použij sekvenční počítadlo požadavků (_requestSequence), aby se ignorovaly opožděné HTTP odpovědi, pokud uživatel klikl na Search opakovaně.
HTTP POST Payload posílaný na apiUrl (s hlavičkami Content-Type: application/json a Authorization: Bearer $apiKey):
Sestav dynamicky Map<String, String> payload = {}; a přidej klíč pouze tehdy, když hodnota .trim().isNotEmpty:
'p_key': filterRowkey
'p_quote': filterQuote
'p_author': filterAuthor
'p_book': filterBook
'p_tags': filterTags
'p_stars': filterStars
'p_fav': filterFavorite
(Backendová SQL funkce search_sheetrows má pro všechny parametry DEFAULT '' a kombinuje vyplněné filtry přes ILIKE s logickou vazbou AND).
Z první položky vráceného JSON pole přečti total_matched_count a ulož do totalMatchedCount.
5. Vstupní bod a URL parametry (lib/main.dart)
Při startu načti config.json.
Přečti query parametry z Uri.base.queryParameters a předvyplň odpovídající sloupcové filtry (podporuj parametry ?key=, ?quote=, ?author=, ?book=, ?tags=, ?stars=, ?fav=), aby šla aplikace otevřít s předvyplněným filtrem z externí Windows aplikace.
Po inicializaci zavolej controller.searchImmediate() pouze tehdy, pokud je controller.hasActiveFilters.value == true.
6. Uživatelské rozhraní (lib/quote_view_screen.dart)
AppBar:
Název aplikace QuoteView (Read-Only).
Výrazné tlačítko Search: je disabled (onPressed: null), pokud !controller.hasActiveFilters.value || controller.isLoading.value. Jinak volá controller.searchImmediate().
Tlačítko Reset: je disabled, pokud !controller.hasActiveFilters.value && controller.visibleRows.isEmpty. Jinak volá controller.resetFilters().
Zobrazení počtu nalezených záznamů: např. Zobrazeno {visibleRows.length} z {totalMatchedCount} záznamů.
Tabulka a sloupcové filtry:
Přehledná webová tabulka (vlastní responzivní rozvržení s pevnou hlavičkou a ListView.builder pro řádky), kde je celý text citátu (quote) dobře čitelný (víceřádkové zalamování textu) a uživatel může text označit a zkopírovat (SelectableText).
Přímo pod hlavičkou každého sloupce (rowkey, quote, author, book, tags, stars, favorite) umísti kompaktní TextField napojený na příslušný filtrační signál (onChanged pouze aktualizuje signál, onSubmitted volá controller.searchImmediate()).
Zobraz LinearProgressIndicator při isLoading == true, chybovou hlášku při errorMessage != null a prázdný stav (např. "Zadejte alespoň jeden filtr a klikněte na Search") pokud nejsou zobrazeny žádné řádky.
Celé UI reaktivně obal pomocí Watch((context) => ...) ze signals_flutter.
