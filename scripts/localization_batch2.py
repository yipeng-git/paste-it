"""French, German, Spanish, and Polish translations (batch 2)."""

from __future__ import annotations

BATCH2_LANGS = ("fr", "de", "es", "pl")

BATCH2: dict[str, dict[str, str]] = {
    "filter.all": {"fr": "Tous les types", "de": "Alle Typen", "es": "Todos los tipos", "pl": "Wszystkie typy"},
    "filter.text": {"fr": "Texte", "de": "Text", "es": "Texto", "pl": "Tekst"},
    "filter.number": {"fr": "Nombre", "de": "Zahl", "es": "Número", "pl": "Liczba"},
    "filter.link": {"fr": "Lien", "de": "Link", "es": "Enlace", "pl": "Link"},
    "filter.image": {"fr": "Image", "de": "Bild", "es": "Imagen", "pl": "Obraz"},
    "filter.file": {"fr": "Fichier", "de": "Datei", "es": "Archivo", "pl": "Plik"},
    "filter.byType": {"fr": "Filtrer par type", "de": "Nach Typ filtern", "es": "Filtrar por tipo", "pl": "Filtruj według typu"},
    "filter.clear": {"fr": "Effacer le filtre de type", "de": "Typfilter löschen", "es": "Borrar filtro de tipo", "pl": "Wyczyść filtr typu"},
    "tab.default": {"fr": "Par défaut", "de": "Standard", "es": "Predeterminado", "pl": "Domyślne"},
    "tab.pinned": {"fr": "Épinglés", "de": "Angeheftet", "es": "Fijados", "pl": "Przypięte"},
    "tab.folder": {"fr": "Dossier", "de": "Ordner", "es": "Carpeta", "pl": "Folder"},
    "clipType.text": {"fr": "Texte", "de": "Text", "es": "Texto", "pl": "Tekst"},
    "clipType.richText": {"fr": "Texte enrichi", "de": "Rich Text", "es": "Texto enriquecido", "pl": "Tekst sformatowany"},
    "clipType.html": {"fr": "HTML", "de": "HTML", "es": "HTML", "pl": "HTML"},
    "clipType.image": {"fr": "Image", "de": "Bild", "es": "Imagen", "pl": "Obraz"},
    "clipType.file": {"fr": "Fichier", "de": "Datei", "es": "Archivo", "pl": "Plik"},
    "clipType.url": {"fr": "Lien", "de": "Link", "es": "Enlace", "pl": "Link"},
    "clipType.mixed": {"fr": "Mixte", "de": "Gemischt", "es": "Mixto", "pl": "Mieszany"},
    "clipType.folder": {"fr": "Dossier", "de": "Ordner", "es": "Carpeta", "pl": "Folder"},
    "clipType.empty": {"fr": "Vide", "de": "Leer", "es": "Vacío", "pl": "Pusto"},
    "clipPreview.oneCharacter": {"fr": "1 caractère", "de": "1 Zeichen", "es": "1 carácter", "pl": "1 znak"},
    "clipPreview.characters": {"fr": "%lld caractères", "de": "%lld Zeichen", "es": "%lld caracteres", "pl": "%lld znaków"},
    "keepHistory.oneDay": {"fr": "1 jour", "de": "1 Tag", "es": "1 día", "pl": "1 dzień"},
    "keepHistory.oneWeek": {"fr": "1 semaine", "de": "1 Woche", "es": "1 semana", "pl": "1 tydzień"},
    "keepHistory.oneMonth": {"fr": "1 mois", "de": "1 Monat", "es": "1 mes", "pl": "1 miesiąc"},
    "keepHistory.forever": {"fr": "Pour toujours", "de": "Für immer", "es": "Para siempre", "pl": "Na zawsze"},
    "stack.fifo": {"fr": "Premier entré, premier sorti", "de": "Zuerst rein, zuerst raus", "es": "Primero en entrar, primero en salir", "pl": "Pierwsze weszło, pierwsze wyszło"},
    "stack.lifo": {"fr": "Dernier entré, premier sorti", "de": "Zuletzt rein, zuerst raus", "es": "Último en entrar, primero en salir", "pl": "Ostatnie weszło, pierwsze wyszło"},
    "stack.fifoHelp": {
        "fr": "Ordre de copie. Cliquez pour inverser.",
        "de": "Kopierreihenfolge. Klicken zum Umkehren.",
        "es": "Orden de copia. Haz clic para invertir.",
        "pl": "Kolejność kopiowania. Kliknij, aby odwrócić.",
    },
    "stack.lifoHelp": {
        "fr": "Le plus récent d'abord. Cliquez pour l'ordre de copie.",
        "de": "Neueste zuerst. Klicken für Kopierreihenfolge.",
        "es": "Lo más reciente primero. Haz clic para orden de copia.",
        "pl": "Najnowsze najpierw. Kliknij dla kolejności kopiowania.",
    },
    "stack.paste": {"fr": "Coller", "de": "Einfügen", "es": "Pegar", "pl": "Wklej"},
    "stack.open": {"fr": "Ouvrir la pile de collage", "de": "Einfügestapel öffnen", "es": "Abrir pila de pegado", "pl": "Otwórz stos wklejania"},
    "stack.close": {"fr": "Fermer la pile de collage", "de": "Einfügestapel schließen", "es": "Cerrar pila de pegado", "pl": "Zamknij stos wklejania"},
    "stack.title": {"fr": "Pile", "de": "Stapel", "es": "Pila", "pl": "Stos"},
    "stack.statusWithCount": {"fr": "Pile · %lld", "de": "Stapel · %lld", "es": "Pila · %lld", "pl": "Stos · %lld"},
    "stack.collecting": {"fr": "Collecte", "de": "Sammeln", "es": "Recopilando", "pl": "Zbieranie"},
    "stack.closeHelp": {"fr": "Fermer la pile de collage (⇧⌘C)", "de": "Einfügestapel schließen (⇧⌘C)", "es": "Cerrar pila de pegado (⇧⌘C)", "pl": "Zamknij stos wklejania (⇧⌘C)"},
    "stack.pasteNext": {"fr": "⌘V colle le suivant", "de": "⌘V fügt das Nächste ein", "es": "⌘V pega el siguiente", "pl": "⌘V wkleja następny"},
    "stack.emptyTitle": {"fr": "Copiez pour remplir la pile", "de": "Kopieren, um den Stapel zu füllen", "es": "Copia para llenar la pila", "pl": "Kopiuj, aby wypełnić stos"},
    "stack.emptySubtitle": {"fr": "Puis ⌘V dans n'importe quelle app", "de": "Dann ⌘V in einer beliebigen App", "es": "Luego ⌘V en cualquier app", "pl": "Potem ⌘V w dowolnej aplikacji"},
    "stack.accessibilityHint": {
        "fr": "Autorisez l'accessibilité pour que ⌘V fasse avancer la pile",
        "de": "Bedienungshilfen erlauben, damit ⌘V den Stapel voranbringt",
        "es": "Concede accesibilidad para que ⌘V avance la pila",
        "pl": "Zezwól na dostępność, aby ⌘V przechodziło do następnego",
    },
    "stack.resizeHelp": {"fr": "Glisser pour redimensionner la hauteur", "de": "Ziehen, um die Höhe zu ändern", "es": "Arrastra para cambiar la altura", "pl": "Przeciągnij, aby zmienić wysokość"},
    "stack.moveToNext": {"fr": "Passer au suivant", "de": "Zum Nächsten", "es": "Mover al siguiente", "pl": "Przenieś do następnego"},
    "stack.delete": {"fr": "Supprimer", "de": "Löschen", "es": "Eliminar", "pl": "Usuń"},
    "menu.openPaste": {"fr": "Ouvrir l'historique", "de": "Verlauf öffnen", "es": "Abrir historial", "pl": "Otwórz historię"},
    "menu.clearStack": {"fr": "Vider la pile de collage", "de": "Einfügestapel leeren", "es": "Vaciar pila de pegado", "pl": "Wyczyść stos wklejania"},
    "menu.pastePlain": {"fr": "Coller sans mise en forme", "de": "Als Text einfügen", "es": "Pegar sin formato", "pl": "Wklej bez formatowania"},
    "menu.pauseCapture": {"fr": "Suspendre la capture", "de": "Erfassung pausieren", "es": "Pausar captura", "pl": "Wstrzymaj przechwytywanie"},
    "menu.resumeCapture": {"fr": "Reprendre la capture", "de": "Erfassung fortsetzen", "es": "Reanudar captura", "pl": "Wznów przechwytywanie"},
    "menu.mcp": {"fr": "MCP", "de": "MCP", "es": "MCP", "pl": "MCP"},
    "menu.copyMcpURL": {"fr": "Copier l'URL MCP", "de": "MCP-URL kopieren", "es": "Copiar URL de MCP", "pl": "Kopiuj adres URL MCP"},
    "menu.preferences": {"fr": "Réglages…", "de": "Einstellungen…", "es": "Preferencias…", "pl": "Ustawienia…"},
    "menu.checkUpdates": {"fr": "Rechercher des mises à jour…", "de": "Nach Updates suchen…", "es": "Buscar actualizaciones…", "pl": "Sprawdź aktualizacje…"},
    "menu.quit": {"fr": "Quitter Paste It", "de": "Paste It beenden", "es": "Salir de Paste It", "pl": "Zakończ Paste It"},
    "menu.more": {"fr": "Plus", "de": "Mehr", "es": "Más", "pl": "Więcej"},
    "menu.statusTooltip": {
        "fr": "Paste It — maintenez ⌘C / ⌘V pour afficher les touches",
        "de": "Paste It — ⌘C / ⌘V gedrückt halten, um die Tasten anzuzeigen",
        "es": "Paste It — mantén ⌘C / ⌘V para ver las teclas",
        "pl": "Paste It — przytrzymaj ⌘C / ⌘V, aby pokazać klawisze",
    },
    "menu.statusClickHint": {
        "fr": "Clic gauche : historique · Clic droit : menu",
        "de": "Linksklick: Verlauf · Rechtsklick: Menü",
        "es": "Clic izquierdo: historial · Clic derecho: menú",
        "pl": "Lewy przycisk: historia · Prawy przycisk: menu",
    },
    "timeline.clearFilter": {"fr": "Effacer le filtre", "de": "Filter löschen", "es": "Borrar filtro", "pl": "Wyczyść filtr"},
    "timeline.selectedCount": {
        "fr": "%lld sélectionnés — Entrée pour coller",
        "de": "%lld ausgewählt — Eingabe zum Einfügen",
        "es": "%lld seleccionados — Intro para pegar",
        "pl": "Wybrano %lld — Return, aby wkleić",
    },
    "timeline.newFolder": {"fr": "Nouveau dossier", "de": "Neuer Ordner", "es": "Nueva carpeta", "pl": "Nowy folder"},
    "timeline.newFolderHelp": {"fr": "Nouveau dossier", "de": "Neuer Ordner", "es": "Nueva carpeta", "pl": "Nowy folder"},
    "timeline.search": {"fr": "Rechercher (⌘F)", "de": "Suchen (⌘F)", "es": "Buscar (⌘F)", "pl": "Szukaj (⌘F)"},
    "timeline.typeToSearch": {
        "fr": "Tapez pour rechercher…",
        "de": "Tippen zum Suchen…",
        "es": "Escribe para buscar…",
        "pl": "Wpisz, aby wyszukać…",
    },
    "timeline.searchHistory": {"fr": "Rechercher dans l'historique", "de": "Verlauf durchsuchen", "es": "Buscar en el historial", "pl": "Przeszukaj historię"},
    "timeline.searchAllHistory": {
        "fr": "Rechercher dans tout l'historique",
        "de": "Gesamten Verlauf durchsuchen",
        "es": "Buscar en todo el historial",
        "pl": "Szukaj w całej historii",
    },
    "timeline.clearFilters": {
        "fr": "Effacer les filtres",
        "de": "Filter zurücksetzen",
        "es": "Borrar filtros",
        "pl": "Wyczyść filtry",
    },
    "timeline.clearSearch": {
        "fr": "Effacer la recherche",
        "de": "Suche löschen",
        "es": "Borrar búsqueda",
        "pl": "Wyczyść wyszukiwanie",
    },
    "timeline.noMatch": {"fr": "Aucun élément correspondant", "de": "Keine passenden Einträge", "es": "No hay elementos coincidentes", "pl": "Brak pasujących elementów"},
    "timeline.noMatchesInScope": {
        "fr": "Aucun résultat dans %@",
        "de": "Keine Treffer in %@",
        "es": "Sin resultados en %@",
        "pl": "Brak wyników w %@",
    },
    "filter.date.header": {
        "fr": "Filtrer par date",
        "de": "Nach Datum filtern",
        "es": "Filtrar por fecha",
        "pl": "Filtruj według daty",
    },
    "filter.date.all": {
        "fr": "Toute période",
        "de": "Beliebiger Zeitraum",
        "es": "Cualquier fecha",
        "pl": "Dowolny czas",
    },
    "filter.date.today": {"fr": "Aujourd'hui", "de": "Heute", "es": "Hoy", "pl": "Dzisiaj"},
    "filter.date.week": {
        "fr": "7 derniers jours",
        "de": "Letzte 7 Tage",
        "es": "Últimos 7 días",
        "pl": "Ostatnie 7 dni",
    },
    "filter.date.month": {
        "fr": "30 derniers jours",
        "de": "Letzte 30 Tage",
        "es": "Últimos 30 días",
        "pl": "Ostatnie 30 dni",
    },
    "filter.source.header": {
        "fr": "Filtrer par app",
        "de": "Nach App filtern",
        "es": "Filtrar por app",
        "pl": "Filtruj według aplikacji",
    },
    "filter.source.all": {
        "fr": "Toutes les apps",
        "de": "Alle Apps",
        "es": "Todas las apps",
        "pl": "Wszystkie aplikacje",
    },
    "filter.clearAll": {
        "fr": "Effacer tous les filtres",
        "de": "Alle Filter löschen",
        "es": "Borrar todos los filtros",
        "pl": "Wyczyść wszystkie filtry",
    },
    "filter.clearDate": {
        "fr": "Effacer le filtre de date",
        "de": "Datumsfilter löschen",
        "es": "Borrar filtro de fecha",
        "pl": "Wyczyść filtr daty",
    },
    "filter.clearSource": {
        "fr": "Effacer le filtre d'app",
        "de": "App-Filter löschen",
        "es": "Borrar filtro de app",
        "pl": "Wyczyść filtr aplikacji",
    },
    "timeline.noTypeInPinned": {
        "fr": "Aucun élément %@ dans Épinglés",
        "de": "Keine %@-Einträge in Angeheftet",
        "es": "No hay elementos %@ en Fijados",
        "pl": "Brak elementów %@ w Przypięte",
    },
    "timeline.noTypeInFolder": {
        "fr": "Aucun élément %@ dans ce dossier",
        "de": "Keine %@-Einträge in diesem Ordner",
        "es": "No hay elementos %@ en esta carpeta",
        "pl": "Brak elementów %@ w tym folderze",
    },
    "timeline.noType": {
        "fr": "Aucun élément %@",
        "de": "Keine %@-Einträge",
        "es": "No hay elementos %@",
        "pl": "Brak elementów %@",
    },
    "timeline.emptyDefault": {
        "fr": "Copiez quelque chose pour créer votre historique",
        "de": "Kopieren Sie etwas, um Ihren Verlauf aufzubauen",
        "es": "Copia algo para crear tu historial",
        "pl": "Skopiuj coś, aby zbudować historię schowka",
    },
    "timeline.emptyPinned": {
        "fr": "Épinglez des éléments pour les garder ici",
        "de": "Einträge anheften, um sie hier zu behalten",
        "es": "Fija elementos para conservarlos aquí",
        "pl": "Przypnij elementy, aby zachować je tutaj",
    },
    "timeline.emptyFolder": {
        "fr": "Ajoutez des éléments à ce dossier depuis le menu contextuel",
        "de": "Einträge über das Kontextmenü zu diesem Ordner hinzufügen",
        "es": "Añade elementos a esta carpeta desde el menú contextual",
        "pl": "Dodaj elementy do tego folderu z menu kontekstowego",
    },
    "timeline.unpin": {"fr": "Désépingler", "de": "Lösen", "es": "Desfijar", "pl": "Odepnij"},
    "timeline.pin": {"fr": "Épingler", "de": "Anheften", "es": "Fijar", "pl": "Przypnij"},
    "timeline.addToFolder": {"fr": "Ajouter au dossier", "de": "Zum Ordner hinzufügen", "es": "Añadir a carpeta", "pl": "Dodaj do folderu"},
    "timeline.removeFromFolder": {"fr": "Retirer du dossier", "de": "Aus Ordner entfernen", "es": "Quitar de carpeta", "pl": "Usuń z folderu"},
    "timeline.delete": {"fr": "Supprimer", "de": "Löschen", "es": "Eliminar", "pl": "Usuń"},
    "timeline.removeFromFolderAction": {"fr": "Retirer du dossier", "de": "Aus Ordner entfernen", "es": "Quitar de carpeta", "pl": "Usuń z folderu"},
    "timeline.copy": {"fr": "Copier dans le presse-papiers", "de": "In Zwischenablage kopieren", "es": "Copiar al portapapeles", "pl": "Kopiuj do schowka"},
    "timeline.copyPlain": {"fr": "Copier en texte brut", "de": "Als Klartext kopieren", "es": "Copiar como texto plano", "pl": "Kopiuj jako zwykły tekst"},
    "timeline.edit": {"fr": "Modifier", "de": "Bearbeiten", "es": "Editar", "pl": "Edytuj"},
    "timeline.cancel": {"fr": "Annuler", "de": "Abbrechen", "es": "Cancelar", "pl": "Anuluj"},
    "timeline.create": {"fr": "Créer", "de": "Erstellen", "es": "Crear", "pl": "Utwórz"},
    "settings.tab.about": {"fr": "À propos", "de": "Über", "es": "Acerca de", "pl": "Informacje"},
    "settings.tab.general": {"fr": "Général", "de": "Allgemein", "es": "General", "pl": "Ogólne"},
    "settings.tab.privacy": {"fr": "Confidentialité", "de": "Datenschutz", "es": "Privacidad", "pl": "Prywatność"},
    "settings.tab.folders": {"fr": "Dossiers", "de": "Ordner", "es": "Carpetas", "pl": "Foldery"},
    "settings.tab.stack": {"fr": "Pile", "de": "Stapel", "es": "Pila", "pl": "Stos"},
    "settings.tab.storage": {"fr": "Stockage", "de": "Speicher", "es": "Almacenamiento", "pl": "Pamięć"},
    "settings.version": {"fr": "Paste It %@ (%@)", "de": "Paste It %@ (%@)", "es": "Paste It %@ (%@)", "pl": "Paste It %@ (%@)"},
    "settings.aboutBlurb": {
        "fr": "Paste It est un gestionnaire de presse-papiers local. L'historique reste sur ce Mac.",
        "de": "Paste It ist ein lokaler Zwischenablage-Manager. Der Verlauf bleibt auf diesem Mac.",
        "es": "Paste It es un gestor de portapapeles local. El historial permanece en este Mac.",
        "pl": "Paste It to lokalny menedżer schowka. Historia pozostaje na tym Macu.",
    },
    "settings.versionLabel": {"fr": "Version", "de": "Version", "es": "Versión", "pl": "Wersja"},
    "settings.showTutorial": {"fr": "Afficher le tutoriel…", "de": "Tutorial anzeigen…", "es": "Mostrar tutorial…", "pl": "Pokaż samouczek…"},
    "settings.whatsNew": {"fr": "Nouveautés…", "de": "Neuigkeiten…", "es": "Novedades…", "pl": "Co nowego…"},
    "settings.checkingUpdates": {"fr": "Recherche de mises à jour…", "de": "Suche nach Updates…", "es": "Buscando actualizaciones…", "pl": "Sprawdzanie aktualizacji…"},
    "settings.pauseCapture": {"fr": "Suspendre la capture du presse-papiers", "de": "Zwischenablage-Erfassung pausieren", "es": "Pausar captura del portapapeles", "pl": "Wstrzymaj przechwytywanie schowka"},
    "settings.pastePlainDefault": {
        "fr": "Coller en texte brut par défaut",
        "de": "Standardmäßig als Klartext einfügen",
        "es": "Pegar como texto plano por defecto",
        "pl": "Domyślnie wklejaj jako zwykły tekst",
    },
    "settings.plainTextFootnote": {
        "fr": "⌃⌘V colle une fois en texte brut, puis restaure le presse-papiers d'origine (accessibilité requise pour le collage auto). Dans l'historique, ⇧↩ colle la sélection en texte brut.",
        "de": "⌃⌘V fügt einmal als Text ein und stellt die ursprüngliche Zwischenablage wieder her (Bedienungshilfen für Auto-Einfügen). Im Verlauf fügt ⇧↩ die Auswahl als Text ein.",
        "es": "⌃⌘V pega una vez como texto plano y restaura el portapapeles original (se requiere accesibilidad para pegado automático). En el historial, ⇧↩ pega la selección como texto plano.",
        "pl": "⌃⌘V wkleja raz jako zwykły tekst, potem przywraca oryginalny schowek (wymagana dostępność do auto-wklejania). W historii ⇧↩ wkleja zaznaczenie jako zwykły tekst.",
    },
    "settings.launchAtLogin": {"fr": "Ouvrir à la connexion", "de": "Beim Anmelden öffnen", "es": "Abrir al iniciar sesión", "pl": "Uruchamiaj przy logowaniu"},
    "settings.keepHistory": {"fr": "Conserver l'historique", "de": "Verlauf behalten", "es": "Conservar historial", "pl": "Zachowaj historię"},
    "settings.maxHistoryItems": {"fr": "Nombre max. d'éléments", "de": "Max. Verlaufseinträge", "es": "Máx. elementos del historial", "pl": "Maks. liczba elementów historii"},
    "settings.clipboardPolling": {"fr": "Interrogation du presse-papiers", "de": "Zwischenablage-Abfrage", "es": "Sondeo del portapapeles", "pl": "Odpytywanie schowka"},
    "settings.seconds": {"fr": "s", "de": "s", "es": "s", "pl": "s"},
    "settings.stackDirection": {"fr": "Direction de collage par défaut", "de": "Standard-Einfügerichtung", "es": "Dirección de pegado predeterminada", "pl": "Domyślny kierunek wklejania"},
    "settings.stackFootnote": {
        "fr": "⇧⌘C ouvre ou ferme la pile de collage. Tant qu'elle contient des éléments, ⌘V dans une app colle le suivant (accessibilité requise). Les contrôles sont dans le panneau Pile et le menu ⋯.",
        "de": "⇧⌘C öffnet oder schließt den Einfügestapel. Solange Einträge vorhanden sind, fügt ⌘V in einer App den nächsten ein (Bedienungshilfen erforderlich). Steuerung im Stapel-Panel und im ⋯-Menü.",
        "es": "⇧⌘C abre o cierra la pila de pegado. Mientras tenga elementos, ⌘V en cualquier app pega el siguiente (se requiere accesibilidad). Los controles están en el panel Pila y el menú ⋯.",
        "pl": "⇧⌘C otwiera lub zamyka stos wklejania. Gdy ma elementy, ⌘V w dowolnej aplikacji wkleja następny (wymagana dostępność). Sterowanie w panelu Stos i menu ⋯.",
    },
    "settings.maxBinaryStorage": {
        "fr": "Stockage binaire max. : %lld Mo",
        "de": "Max. Binärspeicher: %lld MB",
        "es": "Almacenamiento binario máx.: %lld MB",
        "pl": "Maks. pamięć binarna: %lld MB",
    },
    "settings.pruneNow": {"fr": "Nettoyer maintenant", "de": "Jetzt bereinigen", "es": "Limpiar ahora", "pl": "Oczyść teraz"},
    "settings.clearKeepPinned": {
        "fr": "Effacer l'historique, garder les épinglés",
        "de": "Verlauf löschen, Angeheftetes behalten",
        "es": "Borrar historial, conservar fijados",
        "pl": "Wyczyść historię, zachowaj przypięte",
    },
    "settings.clearAllHistory": {"fr": "Tout effacer", "de": "Gesamten Verlauf löschen", "es": "Borrar todo el historial", "pl": "Wyczyść całą historię"},
    "folders.pinnedFooter": {
        "fr": "L'onglet Épinglés ne peut pas être renommé ni supprimé. Utilisez Épingler / Désépingler sur les éléments.",
        "de": "Der Tab Angeheftet kann nicht umbenannt oder gelöscht werden. Anheften/Lösen über die Einträge.",
        "es": "La pestaña Fijados no se puede renombrar ni eliminar. Usa Fijar / Desfijar en los elementos.",
        "pl": "Karty Przypięte nie można zmienić nazwy ani usunąć. Użyj Przypnij / Odepnij na elementach.",
    },
    "folders.noCustom": {"fr": "Aucun dossier personnalisé", "de": "Keine benutzerdefinierten Ordner", "es": "No hay carpetas personalizadas", "pl": "Brak własnych folderów"},
    "folders.rename": {"fr": "Renommer…", "de": "Umbenennen…", "es": "Renombrar…", "pl": "Zmień nazwę…"},
    "folders.addHelp": {"fr": "Ajouter un dossier", "de": "Ordner hinzufügen", "es": "Añadir carpeta", "pl": "Dodaj folder"},
    "folders.renameHelp": {"fr": "Renommer le dossier", "de": "Ordner umbenennen", "es": "Renombrar carpeta", "pl": "Zmień nazwę folderu"},
    "folders.deleteHelp": {"fr": "Supprimer le dossier", "de": "Ordner löschen", "es": "Eliminar carpeta", "pl": "Usuń folder"},
    "folders.footer": {
        "fr": "Créez jusqu'à %lld dossiers personnalisés. Ils apparaissent à côté de Par défaut et Épinglés. Les éléments des dossiers sont conservés lors du nettoyage.",
        "de": "Bis zu %lld benutzerdefinierte Ordner. Sie erscheinen neben Standard und Angeheftet. Ordner-Einträge bleiben bei der Bereinigung erhalten.",
        "es": "Crea hasta %lld carpetas personalizadas. Aparecen junto a Predeterminado y Fijados. Los elementos en carpetas se conservan al limpiar.",
        "pl": "Utwórz do %lld własnych folderów. Pojawią się obok Domyślne i Przypięte. Elementy w folderach są zachowywane przy czyszczeniu.",
    },
    "folders.renameTitle": {"fr": "Renommer le dossier", "de": "Ordner umbenennen", "es": "Renombrar carpeta", "pl": "Zmień nazwę folderu"},
    "folders.namePlaceholder": {"fr": "Nom du dossier", "de": "Ordnername", "es": "Nombre de carpeta", "pl": "Nazwa folderu"},
    "folders.renameConfirm": {"fr": "Renommer", "de": "Umbenennen", "es": "Renombrar", "pl": "Zmień nazwę"},
    "privacy.analytics": {"fr": "Analytique", "de": "Analyse", "es": "Analítica", "pl": "Analityka"},
    "privacy.shareAnalytics": {
        "fr": "Partager des statistiques d'utilisation anonymes",
        "de": "Anonyme Nutzungsstatistiken teilen",
        "es": "Compartir analítica de uso anónima",
        "pl": "Udostępniaj anonimową analitykę użycia",
    },
    "privacy.whatWeCollect": {"fr": "Ce que nous collectons", "de": "Was wir erfassen", "es": "Qué recopilamos", "pl": "Co zbieramy"},
    "privacy.eventsBlurb": {
        "fr": "Les événements aident à améliorer Paste It (activation, panneau, mises à jour). Les données sont anonymes et envoyées à PostHog si activé.",
        "de": "Ereignisse helfen, Paste It zu verbessern (Aktivierung, Panel, Updates). Daten sind anonym und werden bei Aktivierung an PostHog gesendet.",
        "es": "Los eventos ayudan a mejorar Paste It (activación, panel, actualizaciones). Los datos son anónimos y se envían a PostHog si está activado.",
        "pl": "Zdarzenia pomagają ulepszać Paste It (aktywacja, panel, aktualizacje). Dane są anonimowe i wysyłane do PostHog po włączeniu.",
    },
    "privacy.neverCollected": {"fr": "Jamais collecté", "de": "Nie erfasst", "es": "Nunca recopilado", "pl": "Nigdy nie zbierane"},
    "privacy.productEvents": {"fr": "Événements produit", "de": "Produkt-Ereignisse", "es": "Eventos del producto", "pl": "Zdarzenia produktu"},
    "privacy.fullDisclosure": {"fr": "Divulgation complète sur GitHub", "de": "Vollständige Offenlegung auf GitHub", "es": "Divulgación completa en GitHub", "pl": "Pełne ujawnienie na GitHub"},
    "privacy.analyticsFooter": {
        "fr": "Facultatif. Désactivé = aucun événement envoyé. Voir %@ dans le dépôt open source.",
        "de": "Optional. Aus = keine Ereignisse. Siehe %@ im Open-Source-Repo.",
        "es": "Opcional. Desactivado = no se envían eventos. Consulta %@ en el repositorio abierto.",
        "pl": "Opcjonalne. Wyłączone = brak zdarzeń. Zobacz %@ w repozytorium open source.",
    },
    "privacy.noIgnoredApps": {"fr": "Aucune app ignorée", "de": "Keine ignorierten Apps", "es": "No hay apps ignoradas", "pl": "Brak ignorowanych aplikacji"},
    "privacy.addApp": {"fr": "Ajouter une app", "de": "App hinzufügen", "es": "Añadir app", "pl": "Dodaj aplikację"},
    "privacy.removeApp": {"fr": "Retirer l'app", "de": "App entfernen", "es": "Quitar app", "pl": "Usuń aplikację"},
    "privacy.ignoredApps": {"fr": "Apps ignorées", "de": "Ignorierte Apps", "es": "Apps ignoradas", "pl": "Ignorowane aplikacje"},
    "privacy.ignoredAppsFooter": {
        "fr": "Les copies dans ces apps ne sont jamais enregistrées. Utile pour les gestionnaires de mots de passe et apps sensibles.",
        "de": "Kopien in diesen Apps werden nie gespeichert. Für Passwort-Manager und sensible Apps.",
        "es": "Las copias en estas apps nunca se guardan. Útil para gestores de contraseñas y apps sensibles.",
        "pl": "Kopie w tych aplikacjach nie są zapisywane. Dla menedżerów haseł i wrażliwych aplikacji.",
    },
    "privacy.protectedContent": {"fr": "Contenu protégé", "de": "Geschützter Inhalt", "es": "Contenido protegido", "pl": "Chroniona zawartość"},
    "privacy.protectedBlurb": {
        "fr": "Les marqueurs sensibles du presse-papiers — champs de mot de passe, clips temporaires — sont ignorés automatiquement.",
        "de": "Sensible Zwischenablage-Markierungen — Passwortfelder, temporäre Clips — werden automatisch ignoriert.",
        "es": "Los marcadores sensibles del portapapeles — campos de contraseña, clips temporales — se ignoran automáticamente.",
        "pl": "Wrażliwe znaczniki schowka — pola haseł, tymczasowe klipy — są automatycznie ignorowane.",
    },
    "privacy.protectedFooter": {
        "fr": "Apps ignorées excluent toute une app. Contenu protégé exclut uniquement les données sensibles marquées, de toute app.",
        "de": "Ignorierte Apps überspringen alles von einer App. Geschützter Inhalt nur markierte sensible Daten, von jeder App.",
        "es": "Apps ignoradas omiten todo de una app. Contenido protegido solo omite datos sensibles marcados, de cualquier app.",
        "pl": "Ignorowane aplikacje pomijają całą aplikację. Chroniona zawartość pomija tylko oznaczone dane wrażliwe z dowolnej aplikacji.",
    },
    "privacy.addIgnoredApp": {"fr": "Ajouter une app ignorée", "de": "Ignorierte App hinzufügen", "es": "Añadir app ignorada", "pl": "Dodaj ignorowaną aplikację"},
    "privacy.chooseApp": {"fr": "Choisir…", "de": "Auswählen…", "es": "Elegir…", "pl": "Wybierz…"},
    "privacy.search": {"fr": "Rechercher", "de": "Suchen", "es": "Buscar", "pl": "Szukaj"},
    "privacy.loadingApps": {"fr": "Chargement des apps…", "de": "Apps werden geladen…", "es": "Cargando apps…", "pl": "Ładowanie aplikacji…"},
    "privacy.chooseAppPanel": {"fr": "Choisir une app à ignorer", "de": "App zum Ignorieren auswählen", "es": "Elegir una app para ignorar", "pl": "Wybierz aplikację do ignorowania"},
    "onboarding.capture.title": {"fr": "Copier pour enregistrer", "de": "Kopieren zum Speichern", "es": "Copiar para guardar", "pl": "Kopiuj, aby zapisać"},
    "onboarding.paste.title": {"fr": "Choisir dans l'historique", "de": "Aus dem Verlauf wählen", "es": "Elegir del historial", "pl": "Wybierz z historii"},
    "onboarding.browse.title": {"fr": "Aperçu et modification", "de": "Vorschau und Bearbeitung", "es": "Vista previa y edición", "pl": "Podgląd i edycja"},
    "onboarding.organize.title": {"fr": "Collage multiple", "de": "Mehrfach-Einfügen", "es": "Pegado múltiple", "pl": "Wklejanie wielokrotne"},
    "onboarding.stack.title": {"fr": "Pile de collage", "de": "Einfügestapel", "es": "Pila de pegado", "pl": "Stos wklejania"},
    "onboarding.capture.caption": {
        "fr": "Copiez n'importe quoi — Paste It l'enregistre et affiche ⌘C dans la barre de menus.",
        "de": "Alles kopieren — Paste It speichert es und blinkt ⌘C in der Menüleiste.",
        "es": "Copia cualquier cosa — Paste It la guarda y muestra ⌘C en la barra de menús.",
        "pl": "Kopiuj cokolwiek — Paste It zapisuje i miga ⌘C na pasku menu.",
    },
    "onboarding.paste.caption": {
        "fr": "⇧⌘V ouvre l'historique. Double-cliquez un élément, puis ⌘V — ou ⌃⌘V sans mise en forme.",
        "de": "⇧⌘V öffnet den Verlauf. Doppelklick auf Eintrag, dann ⌘V — oder ⌃⌘V ohne Formatierung.",
        "es": "⇧⌘V abre el historial. Doble clic en un elemento, luego ⌘V — o ⌃⌘V sin formato.",
        "pl": "⇧⌘V otwiera historię. Kliknij dwukrotnie element, potem ⌘V — lub ⌃⌘V bez formatowania.",
    },
    "onboarding.browse.caption": {
        "fr": "Appuyez sur Espace pour prévisualiser au-dessus de l'historique. Cliquez le texte pour modifier.",
        "de": "Leertaste für die Vorschau über dem Verlauf. Text anklicken zum Bearbeiten.",
        "es": "Pulsa Espacio para previsualizar sobre el historial. Haz clic en el texto para editar.",
        "pl": "Naciśnij Spację, aby podejrzeć nad historią. Kliknij tekst, aby edytować.",
    },
    "onboarding.organize.caption": {
        "fr": "⌘-cliquez plusieurs éléments, puis Entrée pour les coller dans l'ordre.",
        "de": "⌘-Klick auf mehrere Einträge, dann Eingabe zum Einfügen in Reihenfolge.",
        "es": "⌘-clic en varios elementos, luego Intro para pegarlos en orden.",
        "pl": "⌘-kliknij kilka elementów, potem Return, aby wkleić w kolejności.",
    },
    "onboarding.stack.caption": {
        "fr": "⇧⌘C ouvre une file à droite. Copiez plusieurs éléments, puis ⌘V dans l'app cible un par un.",
        "de": "⇧⌘C öffnet eine Warteschlange rechts. Mehrere Dinge kopieren, dann ⌘V in der Ziel-App nacheinander.",
        "es": "⇧⌘C abre una cola a la derecha. Copia varias cosas, luego ⌘V en la app destino una a una.",
        "pl": "⇧⌘C otwiera kolejkę po prawej. Skopiuj kilka rzeczy, potem ⌘V w docelowej aplikacji po kolei.",
    },
    "onboarding.step.copy": {"fr": "Copier", "de": "Kopieren", "es": "Copiar", "pl": "Kopiuj"},
    "onboarding.step.saved": {"fr": "Enregistré", "de": "Gespeichert", "es": "Guardado", "pl": "Zapisano"},
    "onboarding.step.open": {"fr": "Ouvrir", "de": "Öffnen", "es": "Abrir", "pl": "Otwórz"},
    "onboarding.step.doubleClick": {"fr": "Double-clic", "de": "Doppelklick", "es": "Doble clic", "pl": "Dwuklik"},
    "onboarding.step.paste": {"fr": "Coller", "de": "Einfügen", "es": "Pegar", "pl": "Wklej"},
    "onboarding.step.plain": {"fr": "Brut", "de": "Klartext", "es": "Plano", "pl": "Zwykły"},
    "onboarding.step.space": {"fr": "Espace", "de": "Leertaste", "es": "Espacio", "pl": "Spacja"},
    "onboarding.step.preview": {"fr": "Aperçu", "de": "Vorschau", "es": "Vista previa", "pl": "Podgląd"},
    "onboarding.step.edit": {"fr": "Modifier", "de": "Bearbeiten", "es": "Editar", "pl": "Edytuj"},
    "onboarding.step.cmdClick": {"fr": "⌘-clic", "de": "⌘-Klick", "es": "⌘-clic", "pl": "⌘-klik"},
    "onboarding.step.order": {"fr": "Ordre", "de": "Reihenfolge", "es": "Orden", "pl": "Kolejność"},
    "onboarding.step.return": {"fr": "Entrée", "de": "Eingabe", "es": "Intro", "pl": "Return"},
    "onboarding.demo.next": {"fr": "SUIVANT", "de": "WEITER", "es": "SIGUIENTE", "pl": "DALEJ"},
    "onboarding.demo.clickToEdit": {"fr": "Cliquer pour modifier", "de": "Klicken zum Bearbeiten", "es": "Haz clic para editar", "pl": "Kliknij, aby edytować"},
    "onboarding.demo.copyToCollect": {"fr": "Copier pour collecter", "de": "Kopieren zum Sammeln", "es": "Copiar para recopilar", "pl": "Kopiuj, aby zebrać"},
    "onboarding.demo.doubleClick": {"fr": "Double-clic", "de": "Doppelklick", "es": "Doble clic", "pl": "Dwuklik"},
    "common.cancel": {"fr": "Annuler", "de": "Abbrechen", "es": "Cancelar", "pl": "Anuluj"},
    "common.delete": {"fr": "Supprimer", "de": "Löschen", "es": "Eliminar", "pl": "Usuń"},
    "common.create": {"fr": "Créer", "de": "Erstellen", "es": "Crear", "pl": "Utwórz"},
}


# Product experience actions and recovery.
BATCH2.update({
    "removal.undoShort": {
        "fr": "Annuler",
        "de": "Rückgängig",
        "es": "Deshacer",
        "pl": "Cofnij"
    },
    "removal.namedFolder": {
        "fr": "Retirer de « %@ »",
        "de": "Aus „%@“ entfernen",
        "es": "Quitar de «%@»",
        "pl": "Usuń z „%@”"
    },
    "removal.removedFolder": {
        "fr": "Retiré de « %@ »",
        "de": "Aus „%@“ entfernt",
        "es": "Quitado de «%@»",
        "pl": "Usunięto z „%@”"
    },
    "removal.removedHistory": {
        "fr": "Retiré de l’historique",
        "de": "Aus dem Verlauf entfernt",
        "es": "Quitado del historial",
        "pl": "Usunięto z historii"
    },
    "removal.unpinned": {
        "fr": "Désépinglé",
        "de": "Losgelöst",
        "es": "Desfijado",
        "pl": "Odpięto"
    },
    "removal.restored": {
        "fr": "Retrait annulé",
        "de": "Entfernen rückgängig gemacht",
        "es": "Eliminación deshecha",
        "pl": "Cofnięto usunięcie"
    }
})

BATCH2.update({
    "action.cannotEdit": {
        "fr": "Cet élément ne peut pas être modifié",
        "de": "Dieser Eintrag kann nicht bearbeitet werden",
        "es": "Este elemento no se puede editar",
        "pl": "Nie można edytować tego elementu"
    },
    "action.copied": {
        "fr": "Copié dans le presse-papiers",
        "de": "In die Zwischenablage kopiert",
        "es": "Copiado al portapapeles",
        "pl": "Skopiowano do schowka"
    },
    "action.copiedManual": {
        "fr": "Copié. Revenez à votre app et appuyez sur ⌘V. Autorisez l’accessibilité pour coller directement.",
        "de": "Kopiert. Zur Ziel-App zurückkehren und ⌘V drücken. Für direktes Einfügen Bedienungshilfen erlauben.",
        "es": "Copiado. Vuelve a tu app y pulsa ⌘V. Permite Accesibilidad para pegar directamente.",
        "pl": "Skopiowano. Wróć do aplikacji i naciśnij ⌘V. Zezwól na dostęp do Ułatwień dostępu, aby wklejać bezpośrednio."
    },
    "action.copyOnly": {
        "fr": "Copier uniquement",
        "de": "Nur kopieren",
        "es": "Solo copiar",
        "pl": "Tylko kopiuj"
    },
    "action.copySingle": {
        "fr": "Sélectionnez un seul élément à copier. ⇧Return colle plusieurs éléments en texte brut.",
        "de": "Zum Kopieren einen Eintrag auswählen. ⇧Return fügt mehrere Einträge als reinen Text ein.",
        "es": "Selecciona un elemento para copiar. ⇧Return pega varios como texto sin formato.",
        "pl": "Wybierz jeden element do skopiowania. ⇧Return wkleja wiele elementów jako zwykły tekst."
    },
    "action.dismiss": {
        "fr": "Fermer le message",
        "de": "Meldung schließen",
        "es": "Cerrar mensaje",
        "pl": "Zamknij komunikat"
    },
    "action.enablePaste": {
        "fr": "Activer le collage direct",
        "de": "Direktes Einfügen aktivieren",
        "es": "Activar pegado directo",
        "pl": "Włącz bezpośrednie wklejanie"
    },
    "action.focusChanged": {
        "fr": "Collage arrêté : la destination ou l’autorisation a changé. Activez la destination et réessayez les éléments restants.",
        "de": "Einfügen gestoppt: Ziel oder Berechtigung geändert. Ziel aktivieren und verbleibende Einträge erneut versuchen.",
        "es": "Pegado detenido: cambió el destino o el permiso. Enfoca el destino e intenta pegar los elementos restantes.",
        "pl": "Wklejanie zatrzymane: zmienił się cel lub uprawnienie. Uaktywnij cel i spróbuj wkleić pozostałe elementy."
    },
    "action.multiPermission": {
        "fr": "Autorisez l’accessibilité pour coller plusieurs éléments, ou sélectionnez-en un pour le copier manuellement.",
        "de": "Bedienungshilfen für mehrere Einträge erlauben oder einen Eintrag zum manuellen Kopieren auswählen.",
        "es": "Permite Accesibilidad para pegar varios elementos o selecciona uno para copiarlo manualmente.",
        "pl": "Zezwól na Ułatwienia dostępu, aby wkleić wiele elementów, lub wybierz jeden do ręcznego skopiowania."
    },
    "action.paste": {
        "fr": "Collage direct",
        "de": "Direkt einfügen",
        "es": "Pegado directo",
        "pl": "Bezpośrednie wklejanie"
    },
    "action.pasteSent": {
        "fr": "Demande de collage envoyée",
        "de": "Einfügeanforderung gesendet",
        "es": "Solicitud de pegado enviada",
        "pl": "Wysłano żądanie wklejenia"
    },
    "action.permissionDetail": {
        "fr": "L’accessibilité permet à Paste It d’envoyer ⌘V à l’app cible. Sans autorisation, vous pouvez toujours copier et coller manuellement.",
        "de": "Mit Bedienungshilfen kann Paste It ⌘V an die Ziel-App senden. Ohne Erlaubnis können Sie weiterhin kopieren und manuell einfügen.",
        "es": "Accesibilidad permite a Paste It enviar ⌘V a la app de destino. Sin permiso, puedes copiar y pegar manualmente.",
        "pl": "Ułatwienia dostępu pozwalają Paste It wysyłać ⌘V do aplikacji docelowej. Bez uprawnienia nadal możesz kopiować i wklejać ręcznie."
    },
    "action.permissionNeeded": {
        "fr": "Le collage direct nécessite l’accessibilité",
        "de": "Direktes Einfügen benötigt Bedienungshilfen",
        "es": "El pegado directo requiere Accesibilidad",
        "pl": "Bezpośrednie wklejanie wymaga Ułatwień dostępu"
    },
    "action.permissionReady": {
        "fr": "Le collage direct est activé",
        "de": "Direktes Einfügen ist aktiviert",
        "es": "El pegado directo está activado",
        "pl": "Bezpośrednie wklejanie jest włączone"
    },
    "action.retry": {
        "fr": "Réessayer",
        "de": "Erneut versuchen",
        "es": "Reintentar",
        "pl": "Spróbuj ponownie"
    },
    "action.returnToApp": {
        "fr": "Revenir à l’app",
        "de": "Zur App zurückkehren",
        "es": "Volver a la app",
        "pl": "Wróć do aplikacji"
    },
    "action.selectionCount": {
        "fr": "%lld sélectionnés",
        "de": "%lld ausgewählt",
        "es": "%lld seleccionados",
        "pl": "Wybrano: %lld"
    },
    "action.setting": {
        "fr": "Action principale de l’historique",
        "de": "Hauptaktion im Verlauf",
        "es": "Acción principal del historial",
        "pl": "Główna czynność historii"
    },
    "action.settingDetail": {
        "fr": "Le double-clic, Retour et ⌘1–9 exécutent l’action choisie. Le collage direct est le réglage par défaut. ⇧Retour colle toujours en texte brut.",
        "de": "Doppelklick, Return und ⌘1–9 führen die gewählte Aktion aus. Direktes Einfügen ist der Standard. ⇧Return fügt immer reinen Text ein.",
        "es": "Doble clic, Retorno y ⌘1–9 ejecutan la acción elegida. Pegar directamente es la opción predeterminada. ⇧Retorno siempre pega texto sin formato.",
        "pl": "Dwuklik, Return i ⌘1–9 wykonują wybraną czynność. Domyślnie wklejają bezpośrednio. ⇧Return zawsze wkleja zwykły tekst."
    },
    "action.tutorial": {
        "fr": "Sélectionnez un élément, ⌘C pour copier, puis ⌘V dans votre app. Choisissez Collage direct dans les réglages pour une seule action.",
        "de": "Eintrag auswählen, mit ⌘C kopieren, dann in der Ziel-App ⌘V drücken. Für einen Schritt in den Einstellungen Direkt einfügen wählen.",
        "es": "Selecciona un elemento, copia con ⌘C y pulsa ⌘V en tu app. Elige Pegado directo en Ajustes para hacerlo en un paso.",
        "pl": "Wybierz element, skopiuj przez ⌘C i wklej przez ⌘V w aplikacji. Wybierz Bezpośrednie wklejanie w ustawieniach, aby zrobić to jednym krokiem."
    },
    "action.writeFailed": {
        "fr": "Impossible de copier. Le contenu ou le fichier joint est peut-être indisponible. Restaurez le fichier et réessayez.",
        "de": "Kopieren fehlgeschlagen. Inhalt oder Anhang möglicherweise nicht verfügbar. Datei wiederherstellen und erneut versuchen.",
        "es": "No se pudo copiar. El contenido o archivo adjunto podría no estar disponible. Restaura el archivo y reintenta.",
        "pl": "Nie udało się skopiować. Treść lub załącznik mogą być niedostępne. Przywróć plik i spróbuj ponownie."
    },
    "removal.clearKeepSaved": {
        "fr": "Effacer l’historique, garder les épinglés et dossiers…",
        "de": "Verlauf löschen, Angeheftetes und Ordner behalten…",
        "es": "Borrar historial, conservar fijados y carpetas…",
        "pl": "Wyczyść historię, zachowaj przypięte i foldery…"
    },
    "removal.confirmCount": {
        "fr": "%lld éléments seront supprimés définitivement. Cette action est irréversible et met fin à l’annulation des retraits précédents.",
        "de": "%lld Einträge werden endgültig gelöscht. Dies ist nicht rückgängig zu machen und beendet das Rückgängigmachen vorheriger Entfernungen.",
        "es": "Se eliminarán permanentemente %lld elementos. No se puede deshacer y finaliza la opción de deshacer retiradas anteriores.",
        "pl": "Liczba elementów do trwałego usunięcia: %lld. Nie można tego cofnąć; kończy to też możliwość cofnięcia wcześniejszych usunięć."
    },
    "removal.confirmDelete": {
        "fr": "Supprimer les éléments vérifiés",
        "de": "Geprüfte Einträge löschen",
        "es": "Eliminar elementos revisados",
        "pl": "Usuń sprawdzone elementy"
    },
    "removal.confirmTitle": {
        "fr": "Vérifier le nettoyage de l’historique",
        "de": "Verlaufsbereinigung prüfen",
        "es": "Revisar limpieza del historial",
        "pl": "Sprawdź czyszczenie historii"
    },
    "removal.everywhere": {
        "fr": "Supprimer partout",
        "de": "Überall löschen",
        "es": "Eliminar de todas partes",
        "pl": "Usuń ze wszystkich miejsc"
    },
    "removal.everywhereDetail": {
        "fr": "Supprimer cet élément de l’historique, des épinglés et de tous les dossiers ? Cette action est irréversible.",
        "de": "Diesen Eintrag aus Verlauf, Angeheftet und allen Ordnern löschen? Dies kann nicht rückgängig gemacht werden.",
        "es": "¿Eliminar este elemento del historial, los fijados y todas las carpetas? No se puede deshacer.",
        "pl": "Usunąć ten element z historii, przypiętych i wszystkich folderów? Nie można tego cofnąć."
    },
    "removal.failedTitle": {
        "fr": "L’historique n’a pas été modifié",
        "de": "Verlauf wurde nicht geändert",
        "es": "El historial no se modificó",
        "pl": "Historia nie została zmieniona"
    },
    "removal.history": {
        "fr": "Retirer de l’historique",
        "de": "Aus Verlauf entfernen",
        "es": "Retirar del historial",
        "pl": "Usuń z historii"
    },
    "removal.includeSaved": {
        "fr": "Les épinglés et tous les dossiers sont inclus. Les dossiers eux-mêmes sont conservés.",
        "de": "Angeheftete Einträge und alle Ordnerinhalte sind eingeschlossen. Die Ordner selbst bleiben erhalten.",
        "es": "Incluye los fijados y todas las carpetas. Las carpetas en sí se conservarán.",
        "pl": "Obejmuje przypięte elementy i wszystkie foldery. Same foldery zostaną zachowane."
    },
    "removal.keepSaved": {
        "fr": "Les éléments épinglés et ceux des dossiers seront conservés.",
        "de": "Angeheftete Einträge und Einträge in Ordnern bleiben erhalten.",
        "es": "Se conservarán los elementos fijados y los de las carpetas.",
        "pl": "Przypięte elementy i elementy w folderach zostaną zachowane."
    },
    "removal.newRetention": {
        "fr": "Nouvelle durée de conservation : %@",
        "de": "Neue Aufbewahrungsdauer: %@",
        "es": "Nuevo periodo de conservación: %@",
        "pl": "Nowy okres przechowywania: %@"
    },
    "removal.saveFailed": {
        "fr": "Impossible d’enregistrer. L’historique a été restauré ; réessayez.",
        "de": "Änderung konnte nicht gespeichert werden. Verlauf wiederhergestellt; erneut versuchen.",
        "es": "No se pudo guardar el cambio. Se restauró el historial; reintenta.",
        "pl": "Nie udało się zapisać zmiany. Historia została przywrócona; spróbuj ponownie."
    },
    "removal.stillSaved": {
        "fr": "Retiré de l’historique ; conservé dans les épinglés ou les dossiers",
        "de": "Aus Verlauf entfernt; weiterhin angeheftet oder in Ordnern gespeichert",
        "es": "Retirado del historial; sigue guardado en fijados o carpetas",
        "pl": "Usunięto z historii; nadal zapisane w przypiętych lub folderach"
    },
    "removal.undo": {
        "fr": "Annuler le retrait",
        "de": "Entfernen rückgängig machen",
        "es": "Deshacer retirada",
        "pl": "Cofnij usunięcie"
    },
    "removal.undoHelp": {
        "fr": "Annuler les retraits récents pendant 30 secondes (⌘Z).",
        "de": "Entfernungen 30 Sekunden lang rückgängig machen (⌘Z).",
        "es": "Deshacer retiradas recientes durante 30 segundos (⌘Z).",
        "pl": "Cofnij ostatnie usunięcia przez 30 sekund (⌘Z)."
    }
})


# Native settings navigation and grouped forms.
BATCH2.update({
    "settings.windowTitle": {
        "fr": "Réglages de Paste It",
        "de": "Paste It Einstellungen",
        "es": "Ajustes de Paste It",
        "pl": "Ustawienia Paste It"
    },
    "settings.sidebar.clipboard": {"fr": "Presse-papiers", "de": "Zwischenablage", "es": "Portapapeles", "pl": "Schowek"},
    "settings.tab.clipboard": {
        "fr": "Presse-papiers et historique",
        "de": "Zwischenablage & Verlauf",
        "es": "Portapapeles e historial",
        "pl": "Schowek i historia"
    },
    "settings.group.startup": {
        "fr": "Démarrage",
        "de": "Start",
        "es": "Inicio",
        "pl": "Uruchamianie"
    },
    "settings.group.pasting": {
        "fr": "Collage",
        "de": "Einfügen",
        "es": "Pegado",
        "pl": "Wklejanie"
    },
    "settings.group.shortcuts": {
        "fr": "Raccourcis clavier",
        "de": "Tastaturkurzbefehle",
        "es": "Atajos de teclado",
        "pl": "Skróty klawiszowe"
    },
    "settings.group.capture": {
        "fr": "Capture",
        "de": "Erfassung",
        "es": "Captura",
        "pl": "Przechwytywanie"
    },
    "settings.group.history": {
        "fr": "Historique",
        "de": "Verlauf",
        "es": "Historial",
        "pl": "Historia"
    },
    "settings.group.advanced": {
        "fr": "Avancé",
        "de": "Erweitert",
        "es": "Avanzado",
        "pl": "Zaawansowane"
    },
    "settings.group.permissions": {
        "fr": "Autorisations système",
        "de": "Systemberechtigungen",
        "es": "Permisos del sistema",
        "pl": "Uprawnienia systemowe"
    },
    "settings.group.cleanup": {
        "fr": "Nettoyage de l’historique",
        "de": "Verlauf bereinigen",
        "es": "Limpieza del historial",
        "pl": "Czyszczenie historii"
    },
    "settings.group.updates": {
        "fr": "Mises à jour",
        "de": "Updates",
        "es": "Actualizaciones",
        "pl": "Aktualizacje"
    },
    "settings.automaticallyCheckUpdates": {
        "fr": "Rechercher automatiquement les mises à jour",
        "de": "Automatisch nach Updates suchen",
        "es": "Buscar actualizaciones automáticamente",
        "pl": "Automatycznie sprawdzaj dostępność aktualizacji"
    },
    "settings.automaticallyDownloadUpdates": {
        "fr": "Télécharger automatiquement les mises à jour",
        "de": "Updates automatisch laden",
        "es": "Descargar actualizaciones automáticamente",
        "pl": "Automatycznie pobieraj aktualizacje"
    },
    "settings.automaticUpdatesHelp": {
        "fr": "Les mises à jour sont téléchargées en arrière-plan. Lorsqu’une mise à jour est prête, vous serez invité à redémarrer Paste It. Vous pouvez aussi l’installer à la fermeture de l’application.",
        "de": "Updates werden im Hintergrund geladen. Sobald ein Update bereit ist, werden Sie aufgefordert, Paste It neu zu starten. Sie können es auch beim Beenden der App installieren.",
        "es": "Las actualizaciones se descargan en segundo plano. Cuando una actualización esté lista, se te pedirá que reinicies Paste It. También puedes instalarla al salir de la aplicación.",
        "pl": "Aktualizacje są pobierane w tle. Gdy aktualizacja będzie gotowa, pojawi się prośba o ponowne uruchomienie Paste It. Możesz ją też zainstalować przy zamknięciu aplikacji."
    },
    "settings.group.help": {
        "fr": "Aide",
        "de": "Hilfe",
        "es": "Ayuda",
        "pl": "Pomoc"
    },
    "settings.featureGuide": {
        "fr": "Guide des fonctionnalités…",
        "de": "Funktionsübersicht…",
        "es": "Guía de funciones…",
        "pl": "Przewodnik po funkcjach…"
    },
    "onboarding.skip": {
        "fr": "Ignorer",
        "de": "Überspringen",
        "es": "Omitir",
        "pl": "Pomiń"
    },
    "onboarding.back": {
        "fr": "Retour",
        "de": "Zurück",
        "es": "Atrás",
        "pl": "Wstecz"
    },
    "onboarding.interactive.sampleClip": {
        "fr": "Paste It garde vos copies en local, prêtes dès que vous en avez besoin.",
        "de": "Paste It speichert Ihre Kopien lokal — jederzeit sofort griffbereit.",
        "es": "Paste It guarda tus copias en local, listas cuando las necesites.",
        "pl": "Paste It zapisuje Twoje kopie lokalnie — gotowe, gdy ich potrzebujesz."
    },
    "onboarding.v2.copy.title": {
        "fr": "Copiez cet extrait pour l’enregistrer",
        "de": "Diesen Text kopieren, um ihn zu sichern",
        "es": "Copia este texto para guardarlo",
        "pl": "Skopiuj ten fragment, aby go zapisać"
    },
    "onboarding.v2.copy.subtitle": {
        "fr": "Appuyez sur ⌘C — les touches s’allument et ⌘C clignote dans la barre des menus.",
        "de": "Drücken Sie ⌘C — die Tasten leuchten auf und ⌘C blinkt in der Menüleiste.",
        "es": "Pulsa ⌘C ahora — verás iluminarse las teclas y parpadear ⌘C en la barra de menú.",
        "pl": "Naciśnij ⌘C — zobaczysz podświetlone klawisze i błysk ⌘C na pasku menu."
    },
    "onboarding.v2.copy.badge": {
        "fr": "Extrait exemple",
        "de": "Beispiel-Clip",
        "es": "Ejemplo",
        "pl": "Przykład"
    },
    "onboarding.v2.copy.captured": {
        "fr": "Enregistré !",
        "de": "Gesichert!",
        "es": "¡Guardado!",
        "pl": "Zapisano!"
    },
    "onboarding.v2.copy.button": {
        "fr": "Copier l’exemple",
        "de": "Beispiel kopieren",
        "es": "Copiar ejemplo",
        "pl": "Kopiuj przykład"
    },
    "onboarding.v2.or": {
        "fr": "ou",
        "de": "oder",
        "es": "o",
        "pl": "lub"
    },
    "onboarding.v2.step.copy": {
        "fr": "Copier",
        "de": "Kopieren",
        "es": "Copiar",
        "pl": "Kopiuj"
    },
    "onboarding.v2.step.open": {
        "fr": "Ouvrir",
        "de": "Verlauf öffnen",
        "es": "Abrir panel",
        "pl": "Otwórz panel"
    },
    "onboarding.v2.step.paste": {
        "fr": "Coller",
        "de": "Einfügen",
        "es": "Pegar",
        "pl": "Wklej"
    },
    "onboarding.v2.input.label": {
        "fr": "Zone de saisie",
        "de": "Übungs-Eingabefeld",
        "es": "Campo de práctica",
        "pl": "Pole ćwiczeń"
    },
    "onboarding.v2.focus.title": {
        "fr": "Cliquez dans le champ ci-dessous pour placer le curseur",
        "de": "Klicken Sie in das Eingabefeld unten, um den Cursor zu setzen",
        "es": "Haz clic en el campo de abajo para colocar el cursor",
        "pl": "Kliknij pole poniżej, aby ustawić kursor"
    },
    "onboarding.v2.focus.subtitle": {
        "fr": "Comme dans Notes ou Messages : cliquez d’abord là où le texte doit être collé.",
        "de": "Wie in Notizen oder Nachrichten: Klicken Sie zuerst dorthin, wo eingefügt werden soll.",
        "es": "Igual que en Notas o Mensajes: haz clic primero donde quieras pegar el texto.",
        "pl": "Tak jak w Notatkach czy Wiadomościach: najpierw kliknij miejsce docelowe."
    },
    "onboarding.v2.focus.clickTag": {
        "fr": "Étape 1 : cliquer ici",
        "de": "Schritt 1: Hier klicken",
        "es": "Paso 1: haz clic aquí",
        "pl": "Krok 1: kliknij tutaj"
    },
    "onboarding.v2.focus.cursorReadyTag": {
        "fr": "Curseur actif",
        "de": "Cursor aktiv",
        "es": "Cursor activo",
        "pl": "Kursor aktywny"
    },
    "onboarding.v2.focus.placeholderTap": {
        "fr": "Cliquez ici pour placer votre curseur…",
        "de": "Hier klicken, um den Cursor zu platzieren…",
        "es": "Haz clic aquí para colocar el cursor…",
        "pl": "Kliknij tutaj, aby ustawić kursor…"
    },
    "onboarding.v2.focus.placeholderReady": {
        "fr": "Le texte collé apparaîtra juste ici…",
        "de": "Der eingefügte Text erscheint genau hier…",
        "es": "El texto pegado aparecerá justo aquí…",
        "pl": "Wklejony tekst pojawi się dokładnie tutaj…"
    },
    "onboarding.v2.focus.inlineBeforeFocus": {
        "fr": "Après avoir cliqué dans le champ ci-dessus, appuyez sur ⇧⌘V :",
        "de": "Nach dem Klick ins Feld oben drücken Sie ⇧⌘V:",
        "es": "Tras hacer clic en el campo de arriba, pulsa ⇧⌘V:",
        "pl": "Po kliknięciu pola powyżej naciśnij ⇧⌘V:"
    },
    "onboarding.v2.open.title": {
        "fr": "Ouvrez maintenant le panneau avec ⇧⌘V",
        "de": "Öffnen Sie jetzt das Panel mit ⇧⌘V",
        "es": "Ahora abre el panel con ⇧⌘V",
        "pl": "Teraz otwórz panel skrótem ⇧⌘V"
    },
    "onboarding.v2.open.subtitle": {
        "fr": "Le curseur clignote dans le champ. Appuyez sur ⇧⌘V pour afficher Paste It.",
        "de": "Der Cursor blinkt im Feld. Drücken Sie ⇧⌘V, um Paste It einzublenden.",
        "es": "El cursor parpadea en el campo. Pulsa ⇧⌘V para abrir Paste It.",
        "pl": "Kursor miga w polu. Naciśnij ⇧⌘V, aby wyświetlić Paste It."
    },
    "onboarding.v2.open.inlinePrompt": {
        "fr": "Maintenez maintenant ⇧ + ⌘ et appuyez sur V :",
        "de": "Halten Sie jetzt ⇧ + ⌘ gedrückt und drücken Sie V:",
        "es": "Ahora mantén ⇧ + ⌘ y pulsa V para abrir Paste It:",
        "pl": "Przytrzymaj teraz ⇧ + ⌘ i naciśnij V:"
    },
    "onboarding.v2.open.conflict": {
        "fr": "⇧⌘V est peut-être utilisé par une autre app.",
        "de": "⇧⌘V wird möglicherweise von einer anderen App genutzt.",
        "es": "Puede que otra app esté usando ⇧⌘V.",
        "pl": "Skrót ⇧⌘V może być używany przez inną aplikację."
    },
    "onboarding.v2.open.fallback": {
        "fr": "Ouvrir l’historique",
        "de": "Verlauf öffnen",
        "es": "Abrir historial",
        "pl": "Otwórz historię"
    },
    "onboarding.v2.pick.title": {
        "fr": "Collez la carte dans le champ ci-dessus",
        "de": "Fügen Sie die Karte in das Feld oben ein",
        "es": "Pega la tarjeta en el campo de arriba",
        "pl": "Wklej kartę do pola powyżej"
    },
    "onboarding.v2.pick.subtitle": {
        "fr": "Double-cliquez sur la carte en bas ou appuyez sur Retour pour coller dans le champ.",
        "de": "Doppelklicken Sie unten auf die Karte oder drücken Sie Return zum Einfügen.",
        "es": "Haz doble clic en la tarjeta de abajo o pulsa Intro para pegarla en el campo.",
        "pl": "Kliknij dwukrotnie kartę na dole lub naciśnij Return, aby wkleić do pola."
    },
    "onboarding.v2.pick.targetTag": {
        "fr": "En attente du collage…",
        "de": "Warte auf Einfügen…",
        "es": "Esperando pegado…",
        "pl": "Oczekiwanie na wklejenie…"
    },
    "onboarding.v2.pick.inlinePrompt": {
        "fr": "Dans le panneau en bas, appuyez sur Retour ou double-cliquez sur la carte :",
        "de": "Drücken Sie im Verlauf unten Return oder doppelklicken Sie auf die Karte:",
        "es": "En el panel de abajo, pulsa Intro o haz doble clic en la tarjeta:",
        "pl": "W panelu na dole naciśnij Return lub kliknij dwukrotnie kartę:"
    },
    "onboarding.v2.pick.alt": {
        "fr": "Appuyez sur Retour, ⌘1 ou double-cliquez sur la carte",
        "de": "Drücken Sie Return, ⌘1 oder doppelklicken Sie unten",
        "es": "Pulsa Intro, ⌘1 o haz doble clic en la tarjeta",
        "pl": "Naciśnij Return, ⌘1 lub kliknij dwukrotnie kartę"
    },
    "onboarding.v2.ax.title": {
        "fr": "Activer le collage en une étape",
        "de": "Direktes Einfügen aktivieren",
        "es": "Activa el pegado en un paso",
        "pl": "Włącz wklejanie jednym krokiem"
    },
    "onboarding.v2.ax.subtitle": {
        "fr": "Autorisez l’Accessibilité une fois pour coller directement dans toute app Mac.",
        "de": "Erlauben Sie Bedienungshilfen einmalig für direktes Einfügen in jeder App.",
        "es": "Permite Accesibilidad una vez para pegar directo en cualquier app del Mac.",
        "pl": "Włącz Dostępność raz, aby wklejać bezpośrednio w każdej aplikacji."
    },
    "onboarding.v2.ax.step1": {
        "fr": "1. Cliquez sur « Autoriser l’Accessibilité… » ci-dessous.",
        "de": "1. Klicken Sie unten auf „Bedienungshilfen erlauben…“.",
        "es": "1. Haz clic en «Permitir Accesibilidad…» abajo.",
        "pl": "1. Kliknij poniżej „Włącz Dostępność…”."
    },
    "onboarding.v2.ax.step2": {
        "fr": "2. Activez Paste It dans Confidentialité et sécurité → Accessibilité : nous collerons automatiquement.",
        "de": "2. Aktivieren Sie Paste It unter Datenschutz & Sicherheit → Bedienungshilfen — wir fügen dann automatisch ein.",
        "es": "2. Activa Paste It en Privacidad y seguridad → Accesibilidad y pegaremos automáticamente.",
        "pl": "2. Włącz Paste It w Prywatność i ochrona → Dostępność — wrócimy i wkleimy automatycznie."
    },
    "onboarding.v2.ax.waiting": {
        "fr": "En attente — débloque aussi ⌃⌘V (texte brut) et Paste Stack",
        "de": "Warte auf Freigabe — schaltet auch ⌃⌘V & Paste Stack frei",
        "es": "Esperando permiso — también activa ⌃⌘V sin formato y Paste Stack",
        "pl": "Oczekiwanie — odblokowuje też ⌃⌘V (czysty tekst) i Paste Stack"
    },
    "onboarding.v2.ax.grantButton": {
        "fr": "Autoriser l’Accessibilité…",
        "de": "Bedienungshilfen erlauben…",
        "es": "Permitir Accesibilidad…",
        "pl": "Włącz Dostępność…"
    },
    "onboarding.v2.ax.skipButton": {
        "fr": "Utiliser « Copier uniquement »",
        "de": "Stattdessen „Nur kopieren“ nutzen",
        "es": "Usar solo Copiar en su lugar",
        "pl": "Użyj trybu Tylko kopiuj"
    },
    "onboarding.v2.manual.title": {
        "fr": "Collez dans la zone",
        "de": "In das Feld einfügen",
        "es": "Pega en el cuadro",
        "pl": "Wklej w pole"
    },
    "onboarding.v2.manual.subtitle": {
        "fr": "Copié ! Appuyez sur ⌘V dans la zone de test pour terminer.",
        "de": "Kopiert! Drücken Sie ⌘V im Übungsfeld zum Abschließen.",
        "es": "¡Copiado! Pulsa ⌘V en el cuadro de práctica para terminar.",
        "pl": "Skopiowano! Naciśnij ⌘V w polu ćwiczeń, aby zakończyć."
    },
    "onboarding.v2.manual.placeholder": {
        "fr": "Cliquez ici et appuyez sur ⌘V…",
        "de": "Hier klicken und ⌘V drücken…",
        "es": "Haz clic aquí y pulsa ⌘V para pegar…",
        "pl": "Kliknij tutaj i naciśnij ⌘V…"
    },
    "onboarding.v2.manual.targetTag": {
        "fr": "Appuyez sur ⌘V ici",
        "de": "Hier ⌘V drücken",
        "es": "Pulsa ⌘V aquí",
        "pl": "Naciśnij tu ⌘V"
    },
    "onboarding.v2.done.pastedTag": {
        "fr": "Collé !",
        "de": "Eingefügt!",
        "es": "¡Pegado!",
        "pl": "Wklejono!"
    },
    "onboarding.v2.done.title": {
        "fr": "Tout est prêt !",
        "de": "Alles bereit!",
        "es": "¡Todo listo!",
        "pl": "Wszystko gotowe!"
    },
    "onboarding.v2.done.subtitle": {
        "fr": "Copié, ouvert avec ⇧⌘V et collé. Paste It reste discret dans la barre des menus.",
        "de": "Kopiert, mit ⇧⌘V geöffnet und eingefügt. Paste It läuft ruhig in Ihrer Menüleiste.",
        "es": "Copiado, abierto con ⇧⌘V y pegado. Paste It queda listo en tu barra de menú.",
        "pl": "Skopiowano, otwarto przez ⇧⌘V i wklejono. Paste It działa cicho na pasku menu."
    },
    "onboarding.v2.done.modeDirect": {
        "fr": "Collage direct activé — collage en une étape prêt",
        "de": "Direktes Einfügen aktiv — sofort bereit",
        "es": "Pegado directo activado — listo en un paso",
        "pl": "Bezpośrednie wklejanie włączone — gotowe"
    },
    "onboarding.v2.done.modeCopyOnly": {
        "fr": "Mode Copier uniquement — modifiable à tout moment dans Réglages",
        "de": "Modus „Nur kopieren“ — jederzeit in den Einstellungen änderbar",
        "es": "Modo solo copiar — activa Pegado directo cuando quieras en Ajustes",
        "pl": "Tryb Tylko kopiuj — bezpośrednie wklejanie włączysz w Ustawieniach"
    },
    "onboarding.v2.done.startButton": {
        "fr": "Commencer à utiliser Paste It",
        "de": "Paste It starten",
        "es": "Empezar a usar Paste It",
        "pl": "Zacznij korzystać z Paste It"
    },
    "settings.tab.historyStorage": {
        "fr": "Historique et stockage",
        "de": "Verlauf & Speicher",
        "es": "Historial y almacenamiento",
        "pl": "Historia i pamięć"
    },
    "settings.tab.stackFolders": {
        "fr": "Pile et dossiers",
        "de": "Stapel & Ordner",
        "es": "Pila y carpetas",
        "pl": "Stos i foldery"
    },
    "settings.tab.privacyIntegrations": {
        "fr": "Confidentialité et intégrations",
        "de": "Datenschutz & Integrationen",
        "es": "Privacidad e integraciones",
        "pl": "Prywatność i integracje"
    },
    "settings.sidebar.historyStorage": {
        "fr": "Historique",
        "de": "Verlauf & Speicher",
        "es": "Historial",
        "pl": "Historia i pamięć"
    },
    "settings.sidebar.stackFolders": {
        "fr": "Pile et dossiers",
        "de": "Stapel & Ordner",
        "es": "Pila y carpetas",
        "pl": "Stos i foldery"
    },
    "settings.sidebar.privacyIntegrations": {
        "fr": "Confidentialité",
        "de": "Datenschutz",
        "es": "Privacidad",
        "pl": "Prywatność"
    },
    "settings.defaultBadge": {
        "fr": "Par défaut",
        "de": "Standard",
        "es": "Predeterminado",
        "pl": "Domyślne"
    },
    "settings.pasteCardSubtitle": {
        "fr": "Double-clic, Entrée ou ⌘1–9 colle directement dans l’app active.",
        "de": "Doppelklick, Eingabe oder ⌘1–9 fügt direkt in die aktive App ein.",
        "es": "Doble clic, Intro o ⌘1–9 pega directamente en la app activa.",
        "pl": "Dwuklik, Return lub ⌘1–9 wkleja od razu do aktywnej aplikacji."
    },
    "settings.copyCardSubtitle": {
        "fr": "Copie dans le presse-papiers sans Accessibilité ; appuyez sur ⌘V.",
        "de": "Kopiert ohne Bedienungshilfen in die Zwischenablage; selbst ⌘V drücken.",
        "es": "Copia al portapapeles sin Accesibilidad; pulsa ⌘V manualmente.",
        "pl": "Kopiuje do schowka bez Dostępności; naciśnij ⌘V samodzielnie."
    },
    "settings.permissionReadyDetail": {
        "fr": "Accessibilité accordée pour le collage direct, ⌃⌘V et la pile de collage.",
        "de": "Bedienungshilfen aktiv für Direktes Einfügen, ⌃⌘V und Einfügestapel.",
        "es": "Accesibilidad activa para pegado directo, ⌃⌘V y la pila de pegado.",
        "pl": "Dostępność aktywna dla bezpośredniego wklejania, ⌃⌘V i stosu."
    },
    "settings.statusReady": {
        "fr": "Actif",
        "de": "Bereit",
        "es": "Listo",
        "pl": "Gotowe"
    },
    "settings.shortcutPauseCapture": {
        "fr": "Suspendre / reprendre la capture (menu)",
        "de": "Erfassung pausieren / fortsetzen (Menü)",
        "es": "Pausar / reanudar captura (en menú)",
        "pl": "Wstrzymaj / wznów przechwytywanie (menu)"
    },
    "settings.storageQuotaSummary": {
        "fr": "sur %@ de limite · %lld éléments",
        "de": "von %@ Anhangslimit · %lld Einträge",
        "es": "de %@ de límite · %lld elementos",
        "pl": "z limitu %@ · %lld elementów"
    },
    "settings.storageAttachments": {
        "fr": "Pièces jointes",
        "de": "Anhänge",
        "es": "Adjuntos",
        "pl": "Załączniki"
    },
    "settings.storageThumbnails": {
        "fr": "Miniatures",
        "de": "Vorschaubilder",
        "es": "Miniaturas",
        "pl": "Miniatury"
    },
    "settings.storageDatabase": {
        "fr": "Texte et index",
        "de": "Text & Index",
        "es": "Texto e índice",
        "pl": "Tekst i indeks"
    },
    "settings.storageLimitLabel": {
        "fr": "Limite de stockage des pièces jointes",
        "de": "Speicherlimit für Anhänge",
        "es": "Límite de almacenamiento de adjuntos",
        "pl": "Limit pamięci załączników"
    },
    "settings.cleanupUnsavedLabel": {
        "fr": "Éléments non enregistrés",
        "de": "Ungespeicherte Verlaufseinträge",
        "es": "Elementos no guardados",
        "pl": "Niezapisane elementy historii"
    },
    "settings.cleanupEverythingLabel": {
        "fr": "Tout, y compris Épinglés et dossiers",
        "de": "Alles inkl. Angeheftet & Ordner",
        "es": "Todo, incluidos Fijados y carpetas",
        "pl": "Wszystko wraz z Przypiętymi i folderami"
    },
    "settings.stackFifoCardSubtitle": {
        "fr": "Colle dans l’ordre de copie — idéal pour remplir des formulaires.",
        "de": "Fügt in Kopierreihenfolge ein — ideal zum Ausfüllen von Formularen.",
        "es": "Pega en el orden en que copiaste — ideal para rellenar formularios.",
        "pl": "Wkleja w kolejności kopiowania — idealne do formularzy."
    },
    "settings.stackLifoCardSubtitle": {
        "fr": "Colle d’abord la copie la plus récente puis remonte la pile.",
        "de": "Fügt den neuesten Eintrag zuerst ein und geht rückwärts durch den Stapel.",
        "es": "Pega primero la copia más reciente y retrocede por la pila.",
        "pl": "Wkleja najpierw najnowszy element, cofając się po stosie."
    },
    "folders.previewLabel": {
        "fr": "Aperçu des onglets",
        "de": "Vorschau der Verlaufs-Tabs",
        "es": "Vista previa de pestañas",
        "pl": "Podgląd kart osi czasu"
    },
    "folders.pinnedSubtitle": {
        "fr": "Onglet intégré · Épinglez depuis n’importe quel élément",
        "de": "Integrierter Tab · Einträge beliebig anheften oder lösen",
        "es": "Pestaña integrada · Fija o desfija desde cualquier elemento",
        "pl": "Wbudowana karta · Przypinaj lub odpinaj z dowolnego elementu"
    },
    "folders.quotaCount": {
        "fr": "%lld sur %lld dossiers personnalisés utilisés",
        "de": "%lld von %lld eigenen Ordnern verwendet",
        "es": "%lld de %lld carpetas personalizadas en uso",
        "pl": "Użyto %lld z %lld własnych folderów"
    },
    "privacy.protectedInlineBadge": {
        "fr": "Les mots de passe et marqueurs temporaires sont ignorés automatiquement",
        "de": "Passwörter und temporäre Zwischenablage-Marker werden automatisch übersprungen",
        "es": "Las contraseñas y marcadores temporales se omiten automáticamente",
        "pl": "Hasła i tymczasowe znaczniki schowka są pomijane automatycznie"
    },
    "privacy.mcpSection": {
        "fr": "Serveur MCP local",
        "de": "Lokaler MCP-Server",
        "es": "Servidor MCP local",
        "pl": "Lokalny serwer MCP"
    },
    "privacy.mcpEnable": {
        "fr": "Activer le serveur MCP local",
        "de": "Lokalen MCP-Server aktivieren",
        "es": "Activar servidor MCP local",
        "pl": "Włącz lokalny serwer MCP"
    },
    "privacy.mcpReadOnlyBadge": {
        "fr": "Local · Lecture seule",
        "de": "Loopback · Schreibgeschützt",
        "es": "Local · Solo lectura",
        "pl": "Lokalny · Tylko odczyt"
    },
    "privacy.mcpCopied": {
        "fr": "Copié",
        "de": "Kopiert",
        "es": "Copiado",
        "pl": "Skopiowano"
    },
    "privacy.mcpFooter": {
        "fr": "Permet aux agents IA locaux de lire et rechercher l’historique via 127.0.0.1 quand Paste It est ouvert. Aucune modification n’est exposée.",
        "de": "Erlaubt lokalen KI-Agenten das Durchsuchen und Lesen des Verlaufs über 127.0.0.1, solange Paste It läuft. Schreibzugriffe sind ausgeschlossen.",
        "es": "Permite a agentes de IA locales buscar y leer tu historial en 127.0.0.1 mientras Paste It está abierto. Nunca expone escritura.",
        "pl": "Pozwala lokalnym agentom AI przeszukiwać i czytać historię przez 127.0.0.1, gdy Paste It działa. Zapis i zmiana ustawień są niedostępne."
    },
    "settings.unlimitedByStorage": {
        "fr": "Illimité (selon l’espace)",
        "de": "Unbegrenzt (nach Speicherlimit)",
        "es": "Ilimitado (según espacio)",
        "pl": "Bez limitu (wg miejsca)"
    },
    "settings.newMaxItemsNotice": {
        "fr": "Nouvelle limite d’éléments : %@",
        "de": "Neues Eintragslimit: %@",
        "es": "Nuevo límite de elementos: %@",
        "pl": "Nowy limit elementów: %@"
    },
    "settings.sidebarCapturing": {
        "fr": "Capture active",
        "de": "Erfassung aktiv",
        "es": "Capturando",
        "pl": "Przechwytywanie"
    },
    "settings.sidebarPaused": {
        "fr": "En pause",
        "de": "Pausiert",
        "es": "En pausa",
        "pl": "Wstrzymano"
    },
    "settings.sidebarClipCount": {
        "fr": "%lld éléments sur ce Mac",
        "de": "%lld Einträge auf diesem Mac",
        "es": "%lld elementos en este Mac",
        "pl": "%lld elementów na tym Macu"
    },
    "settings.guidePracticeBadge": {
        "fr": "Pratique",
        "de": "Praxis",
        "es": "Práctica",
        "pl": "Ćwiczenie"
    },
    "settings.guidePracticeTitle": {
        "fr": "Exercice interactif",
        "de": "Interaktive Übung",
        "es": "Práctica interactiva",
        "pl": "Ćwiczenie praktyczne"
    },
    "settings.guidePracticeSubtitle": {
        "fr": "Testez la copie, l’ouverture avec ⇧⌘V et le collage dans une zone d’essai.",
        "de": "Kopieren, ⇧⌘V und Einfügen direkt im Übungsfeld ausprobieren.",
        "es": "Prueba copiar, abrir con ⇧⌘V y pegar en un cuadro de práctica real.",
        "pl": "Wypróbuj kopiowanie, ⇧⌘V i wklejanie w polu ćwiczeń na żywo."
    },
    "settings.guideTourTitle": {
        "fr": "Labo fonctions avancées",
        "de": "Profi-Funktionen-Labor",
        "es": "Laboratorio avanzado",
        "pl": "Laboratorium funkcji"
    },
    "settings.guideLabBadge": {
        "fr": "4 ateliers",
        "de": "4 Übungen",
        "es": "4 prácticas",
        "pl": "4 ćwiczenia"
    },
    "settings.guideLabSubtitle": {
        "fr": "Bac à sable interactif : aperçu Espace, édition, multi-sélection et pile de collage.",
        "de": "Interaktive Übungen für Leertasten-Vorschau, Direktbearbeitung, Mehrfachauswahl und Stapel.",
        "es": "Práctica interactiva de vista previa con Espacio, edición, multiselección y Pila.",
        "pl": "Interaktywne ćwiczenia: podgląd Spacją, edycja, wielowybór i Stos wklejania."
    },
    "common.close": {
        "fr": "Fermer",
        "de": "Schließen",
        "es": "Cerrar",
        "pl": "Zamknij"
    },
    "lab.windowTitle": {
        "fr": "Labo des fonctions avancées",
        "de": "Profi-Funktionen-Labor",
        "es": "Laboratorio de funciones avanzadas",
        "pl": "Laboratorium zaawansowanych funkcji"
    },
    "lab.reset": {
        "fr": "Réinitialiser",
        "de": "Zurücksetzen",
        "es": "Reiniciar",
        "pl": "Resetuj"
    },
    "lab.allMasteredBadge": {
        "fr": "4 / 4 maîtrisées ✓",
        "de": "Alle 4 gemeistert ✓",
        "es": "4 / 4 dominadas ✓",
        "pl": "Opanowano 4 / 4 ✓"
    },
    "lab.masteredCountBadge": {
        "fr": "%lld / 4 maîtrisées",
        "de": "%lld / 4 gemeistert",
        "es": "%lld / 4 dominadas",
        "pl": "Opanowano %lld / 4"
    },
    "lab.tab.previewEdit": {
        "fr": "Aperçu & édition",
        "de": "Vorschau & Edit",
        "es": "Vista y edición",
        "pl": "Podgląd i edycja"
    },
    "lab.tab.plainPaste": {
        "fr": "Texte brut",
        "de": "Reiner Text",
        "es": "Texto sin formato",
        "pl": "Czysty tekst"
    },
    "lab.tab.multiSelect": {
        "fr": "Multi-sélection",
        "de": "Mehrfachauswahl",
        "es": "Multiselección",
        "pl": "Wielowybór"
    },
    "lab.tab.pasteStack": {
        "fr": "Pile de collage",
        "de": "Einfügestapel",
        "es": "Pila de pegado",
        "pl": "Stos wklejania"
    },
    "lab.completedTag": {
        "fr": "Terminé ✓",
        "de": "Abgeschlossen ✓",
        "es": "Completado ✓",
        "pl": "Ukończono ✓"
    },
    "lab.nextSkill": {
        "fr": "Suivant →",
        "de": "Nächste Übung →",
        "es": "Siguiente →",
        "pl": "Dalej →"
    },
    "lab.doneButton": {
        "fr": "Terminé",
        "de": "Fertig",
        "es": "Listo",
        "pl": "Gotowe"
    },
    "lab.orWord": {
        "fr": "ou",
        "de": "oder",
        "es": "o",
        "pl": "lub"
    },
    "lab.m0.title": {
        "fr": "Aperçu avec Espace et édition directe",
        "de": "Vorschau per Leertaste & direkt bearbeiten",
        "es": "Vista previa con Espacio y edición directa",
        "pl": "Podgląd Spacją i edycja przed wklejeniem"
    },
    "lab.m0.subtitle": {
        "fr": "Appuyez sur Espace pour ouvrir l’aperçu, puis sur ⌘E (ou cliquez sur le texte) pour le modifier sur place.",
        "de": "Leertaste öffnet die Vorschau, mit ⌘E (oder Klick auf den Text) ändern Sie den Inhalt sofort.",
        "es": "Pulsa Espacio para previsualizar y ⌘E (o haz clic en el texto) para editarlo al instante.",
        "pl": "Naciśnij Spację, aby podejrzeć, a potem ⌘E (lub kliknij tekst), aby edytować w miejscu."
    },
    "lab.m0.step1Hint": {
        "fr": "Étape 1 : Espace pour l’aperçu",
        "de": "Schritt 1: Leertaste drücken",
        "es": "Paso 1: Pulsa Espacio",
        "pl": "Krok 1: Naciśnij Spację"
    },
    "lab.m0.step2Hint": {
        "fr": "Étape 2 : ⌘E ou clic pour modifier",
        "de": "Schritt 2: ⌘E oder Text klicken",
        "es": "Paso 2: ⌘E o clic para editar",
        "pl": "Krok 2: ⌘E lub kliknij tekst"
    },
    "lab.m0.sampleText": {
        "fr": "Point design — Jeu. 15h00 · Salle B",
        "de": "Design-Sync — Do. 15:00 · Raum B",
        "es": "Revisión diseño — Jue 15:00 · Sala B",
        "pl": "Spotkanie projektowe — Czw. 15:00 · Sala B"
    },
    "lab.m0.quickEditedText": {
        "fr": "Point design — Ven. 16h30 · En ligne",
        "de": "Design-Sync — Fr. 16:30 · Online",
        "es": "Revisión diseño — Vie 16:30 · Online",
        "pl": "Spotkanie projektowe — Pt. 16:30 · Online"
    },
    "lab.m0.bubbleHeader": {
        "fr": "Aperçu Espace",
        "de": "Leertasten-Vorschau",
        "es": "Vista previa Espacio",
        "pl": "Podgląd Spacją"
    },
    "lab.m0.saveEdit": {
        "fr": "Enregistrer ↩",
        "de": "Speichern ↩",
        "es": "Guardar ↩",
        "pl": "Zapisz ↩"
    },
    "lab.m0.editButton": {
        "fr": "Modifier (⌘E)",
        "de": "Bearbeiten (⌘E)",
        "es": "Editar (⌘E)",
        "pl": "Edytuj (⌘E)"
    },
    "lab.m0.quickTry": {
        "fr": "Modification rapide :",
        "de": "Schnelländerung:",
        "es": "Cambio rápido:",
        "pl": "Szybka zmiana:"
    },
    "lab.m0.pressSpacePrompt": {
        "fr": "Appuyez sur la barre d’espace (ou cliquez sur Space ci-dessous)",
        "de": "Drücken Sie die Leertaste (oder klicken Sie unten auf Space)",
        "es": "Pulsa la barra espaciadora (o haz clic en Space abajo)",
        "pl": "Naciśnij klawisz Spacji (lub kliknij Space poniżej)"
    },
    "lab.m0.updatedTag": {
        "fr": "Mis à jour",
        "de": "Aktualisiert",
        "es": "Actualizado",
        "pl": "Zaktualizowano"
    },
    "lab.m1.title": {
        "fr": "Collage ponctuel sans mise en forme",
        "de": "Einmalig ohne Formatierung einfügen",
        "es": "Pegado puntual sin formato",
        "pl": "Jednorazowe wklejenie bez formatowania"
    },
    "lab.m1.subtitle": {
        "fr": "Appuyez sur ⌃⌘V (ou ⇧↩ dans l’historique) pour coller en texte brut tout en conservant le presse-papiers enrichi.",
        "de": "⌃⌘V (oder ⇧↩ im Verlauf) entfernt Farben und Größen einmalig, ohne die Originalkopie zu verändern.",
        "es": "Pulsa ⌃⌘V (o ⇧↩ en el historial) para limpiar estilos una vez manteniendo intacto el portapapeles original.",
        "pl": "Naciśnij ⌃⌘V (lub ⇧↩ na osi czasu), aby wkleić czysty tekst bez utraty formatowania w schowku."
    },
    "lab.m1.stepHint": {
        "fr": "Essayez l’option 1 ou 2",
        "de": "Option 1 oder 2 testen",
        "es": "Prueba la opción 1 o 2",
        "pl": "Wypróbuj opcję 1 lub 2"
    },
    "lab.m1.richSourceTitle": {
        "fr": "Presse-papiers actuel (HTML enrichi)",
        "de": "Aktuelle Zwischenablage (Rich HTML)",
        "es": "Portapapeles actual (HTML enriquecido)",
        "pl": "Bieżący schowek (bogaty HTML)"
    },
    "lab.m1.richPreserved": {
        "fr": "Le texte enrichi d’origine est toujours préservé !",
        "de": "Die formatierte Originalkopie bleibt erhalten!",
        "es": "¡El formato original sigue intacto en el portapapeles!",
        "pl": "Oryginalny sformatowany tekst w schowku pozostał nienaruszony!"
    },
    "lab.m1.richWarning": {
        "fr": "Un ⌘V normal collerait le style violet géant.",
        "de": "Normales ⌘V würde die große violette Schrift übernehmen.",
        "es": "Un ⌘V normal pegaría el texto gigante y morado.",
        "pl": "Zwykłe ⌘V wkleiłoby wielki fioletowy styl."
    },
    "lab.m1.targetDocTitle": {
        "fr": "Brouillon d’e-mail",
        "de": "E-Mail-Entwurf",
        "es": "Borrador de correo",
        "pl": "Szkic wiadomości"
    },
    "lab.m1.cleanedBadge": {
        "fr": "Texte brut ✓",
        "de": "Reiner Text ✓",
        "es": "Texto limpio ✓",
        "pl": "Czysty tekst ✓"
    },
    "lab.m1.emailGreeting": {
        "fr": "Bonjour à tous, point rapide :",
        "de": "Hallo Team, kurzes Update:",
        "es": "Hola equipo, actualización rápida:",
        "pl": "Cześć, szybka aktualizacja:"
    },
    "lab.m1.waitingPlaceholder": {
        "fr": "Appuyez sur ⌃⌘V (ou cliquez ci-dessous) pour coller en texte brut…",
        "de": "⌃⌘V drücken (oder unten klicken), um reinen Text einzufügen…",
        "es": "Pulsa ⌃⌘V (o haz clic abajo) para pegar texto limpio aquí…",
        "pl": "Naciśnij ⌃⌘V (lub kliknij poniżej), aby wkleić czysty tekst…"
    },
    "lab.m1.tryButton": {
        "fr": "Coller sans mise en forme (⌃⌘V)",
        "de": "Ohne Formatierung einfügen (⌃⌘V)",
        "es": "Pegar sin formato (⌃⌘V)",
        "pl": "Wklej bez formatowania (⌃⌘V)"
    },
    "lab.m2.title": {
        "fr": "Multi-sélection ⌘-clic et collage séquentiel",
        "de": "⌘-Klick-Mehrfachauswahl & Reihenfolge-Einfügen",
        "es": "Multiselección con ⌘-clic y pegado en orden",
        "pl": "Wielowybór ⌘-klik i wklejanie po kolei"
    },
    "lab.m2.subtitle": {
        "fr": "Cliquez sur plusieurs cartes dans l’ordre voulu (① ② ③), puis appuyez sur Entrée pour tout coller d’un coup.",
        "de": "Mehrere Karten in beliebiger Reihenfolge wählen (① ② ③) und mit Eingabe gesammelt einfügen.",
        "es": "Selecciona varias tarjetas en cualquier orden (① ② ③) y pulsa Intro para pegarlas en secuencia.",
        "pl": "Kliknij kilka kart w dowolnej kolejności (① ② ③), a potem naciśnij Return, aby wkleić je po kolei."
    },
    "lab.m2.step1Hint": {
        "fr": "Étape 1 : Cliquez sur 2–3 cartes",
        "de": "Schritt 1: 2–3 Karten wählen",
        "es": "Paso 1: Elige 2–3 tarjetas",
        "pl": "Krok 1: Kliknij 2–3 karty"
    },
    "lab.m2.step2Hint": {
        "fr": "Étape 2 : Entrée pour coller dans l’ordre",
        "de": "Schritt 2: Eingabe zum Einfügen",
        "es": "Paso 2: Pulsa Intro para pegar",
        "pl": "Krok 2: Return, aby wkleić"
    },
    "lab.m2.card1Label": {
        "fr": "Contact",
        "de": "Kontakt",
        "es": "Contacto",
        "pl": "Kontakt"
    },
    "lab.m2.card2Label": {
        "fr": "E-mail",
        "de": "E-Mail",
        "es": "Correo",
        "pl": "E-mail"
    },
    "lab.m2.card3Label": {
        "fr": "N° commande",
        "de": "Bestell-Nr.",
        "es": "Pedido",
        "pl": "Nr zamówienia"
    },
    "lab.m2.targetTitle": {
        "fr": "Note cible",
        "de": "Zielnotiz",
        "es": "Nota de destino",
        "pl": "Notatka docelowa"
    },
    "lab.m2.pasteSelectedButton": {
        "fr": "Coller %lld éléments dans l’ordre ↩",
        "de": "%lld Einträge der Reihe nach einfügen ↩",
        "es": "Pegar %lld elementos en orden ↩",
        "pl": "Wklej %lld elementów po kolei ↩"
    },
    "lab.m2.emptyTargetHint": {
        "fr": "Cliquez sur 2 ou 3 cartes ci-dessous (essayez en ordre inverse !) puis appuyez sur Entrée…",
        "de": "Wählen Sie unten 2–3 Karten (gern auch rückwärts!) und drücken Sie Eingabe…",
        "es": "Haz clic en 2 o 3 tarjetas abajo (¡prueba en orden inverso!) y pulsa Intro…",
        "pl": "Kliknij 2 lub 3 karty poniżej (spróbuj w odwrotnej kolejności!) i naciśnij Return…"
    },
    "lab.m2.plusClick": {
        "fr": "+ Cliquer cartes",
        "de": "+ Karten klicken",
        "es": "+ Clic en tarjetas",
        "pl": "+ Kliknij karty"
    },
    "lab.m3.title": {
        "fr": "Pile de collage ⇧⌘C pour formulaires",
        "de": "Einfügestapel ⇧⌘C für Formulare",
        "es": "Pila de pegado ⇧⌘C para formularios",
        "pl": "Stos wklejania ⇧⌘C do formularzy"
    },
    "lab.m3.subtitle": {
        "fr": "Ouvrez la pile avec ⇧⌘C, copiez plusieurs champs, puis répétez ⌘V pour remplir le formulaire case par case.",
        "de": "Stapel mit ⇧⌘C öffnen, Felder kopieren und mit wiederholtem ⌘V nacheinander ausfüllen.",
        "es": "Abre la pila con ⇧⌘C, copia varios datos y pulsa ⌘V repetidamente para rellenar cada campo.",
        "pl": "Otwórz stos przez ⇧⌘C, skopiuj elementy, a potem naciskaj ⌘V, aby wypełniać pola jedno po drugim."
    },
    "lab.m3.step1Hint": {
        "fr": "Étape 1 : ⇧⌘C pour ouvrir la pile",
        "de": "Schritt 1: ⇧⌘C öffnet den Stapel",
        "es": "Paso 1: ⇧⌘C abre la pila",
        "pl": "Krok 1: ⇧⌘C otwiera stos"
    },
    "lab.m3.step2Hint": {
        "fr": "Étape 2 : ⌘C ou clic sur les champs",
        "de": "Schritt 2: ⌘C oder Felder klicken",
        "es": "Paso 2: ⌘C o clic en fragmentos",
        "pl": "Krok 2: ⌘C lub kliknij pola"
    },
    "lab.m3.step3Hint": {
        "fr": "Étape 3 : ⌘V pour dépiler et coller",
        "de": "Schritt 3: ⌘V fügt nacheinander ein",
        "es": "Paso 3: ⌘V pega el siguiente",
        "pl": "Krok 3: ⌘V wkleja kolejne"
    },
    "lab.m3.sampleCity": {
        "fr": "Paris, France",
        "de": "Berlin",
        "es": "Madrid",
        "pl": "Warszawa"
    },
    "lab.m3.field1": {
        "fr": "Nom",
        "de": "Name",
        "es": "Nombre",
        "pl": "Imię"
    },
    "lab.m3.field2": {
        "fr": "E-mail",
        "de": "E-Mail",
        "es": "Correo",
        "pl": "E-mail"
    },
    "lab.m3.field3": {
        "fr": "Ville",
        "de": "Ort",
        "es": "Ciudad",
        "pl": "Miasto"
    },
    "lab.m3.sourceHeader": {
        "fr": "1. Copiez des champs dans la file (⌘C ou clic) :",
        "de": "1. Felder in den Stapel kopieren (⌘C oder Klick):",
        "es": "1. Copia campos a la cola (⌘C o clic):",
        "pl": "1. Skopiuj pola do kolejki (⌘C lub klik):"
    },
    "lab.m3.formHeader": {
        "fr": "2. Formulaire cible (appuyez plusieurs fois sur ⌘V) :",
        "de": "2. Zielformular (mehrmals ⌘V drücken):",
        "es": "2. Formulario destino (pulsa ⌘V varias veces):",
        "pl": "2. Formularz docelowy (naciskaj ⌘V):"
    },
    "lab.m3.pasteNextButton": {
        "fr": "Coller suivant (⌘V)",
        "de": "Nächstes (⌘V)",
        "es": "Pegar siguiente (⌘V)",
        "pl": "Wklej następny (⌘V)"
    },
    "lab.m3.awaitingCmdV": {
        "fr": "En attente de ⌘V…",
        "de": "Warte auf ⌘V…",
        "es": "Esperando ⌘V…",
        "pl": "Oczekiwanie na ⌘V…"
    },
    "lab.m3.queueDrained": {
        "fr": "File collée dans l’ordre ✓",
        "de": "Stapel komplett eingefügt ✓",
        "es": "Cola pegada en orden ✓",
        "pl": "Kolejka wklejona po kolei ✓"
    },
    "lab.m3.stackClosed": {
        "fr": "La pile de collage est fermée",
        "de": "Einfügestapel ist geschlossen",
        "es": "La pila de pegado está cerrada",
        "pl": "Stos wklejania jest zamknięty"
    },
    "lab.m1.sampleRichText": {
        "fr": "Lancement T4 — Copier sans style superflu",
        "de": "Q4-Launch — Sauber ohne Formatballast",
        "es": "Lanzamiento Q4 — Texto limpio al instante",
        "pl": "Start Q4 — Czysty tekst bez formatowania"
    },
    "lab.spatial.belowTimeline": {
        "fr": "↓ Utilisez la vraie chronologie en bas",
        "de": "↓ Unten in der echten Timeline bedienen",
        "es": "↓ Opera en la línea de tiempo real abajo",
        "pl": "↓ Działaj na prawdziwej osi czasu poniżej"
    },
    "lab.spatial.hereAndBelow": {
        "fr": "Zone d’essai ci-dessous + chronologie réelle",
        "de": "Übungsfeld unten + echte Timeline",
        "es": "Cuadro de práctica + línea de tiempo real",
        "pl": "Pole ćwiczeń poniżej + prawdziwa oś czasu"
    },
    "lab.spatial.rightStack": {
        "fr": "→ La vraie pile s’ouvre à droite",
        "de": "→ Echter Stapel öffnet sich rechts",
        "es": "→ La pila real se abre a la derecha",
        "pl": "→ Prawdziwy stos otwiera się po prawej"
    },
    "lab.capturePausedNotice": {
        "fr": "Capture en pause — reprenez-la pour envoyer les exemples aux panneaux.",
        "de": "Erfassung pausiert — fortsetzen, damit Beispiele in den Panels erscheinen.",
        "es": "Captura en pausa — reanúdala para ver ejemplos en los paneles reales.",
        "pl": "Przechwytywanie wstrzymane — wznów je, aby przykłady trafiły do paneli."
    },
    "lab.m0.liveSpaceLabel": {
        "fr": "Ouvrir l’aperçu",
        "de": "Blase öffnen",
        "es": "Abrir vista",
        "pl": "Otwórz podgląd"
    },
    "lab.m0.liveEditLabel": {
        "fr": "Modifier puis Échap",
        "de": "Bearbeiten & Esc",
        "es": "Editar y pulsar Esc",
        "pl": "Edytuj i naciśnij Esc"
    },
    "lab.m0.focusTimeline": {
        "fr": "Chronologie ↓",
        "de": "Timeline ↓",
        "es": "Ir abajo ↓",
        "pl": "Oś czasu ↓"
    },
    "lab.m0.liveSavedPrefix": {
        "fr": "Enregistré sur la carte réelle :",
        "de": "In echter Timeline-Karte gespeichert:",
        "es": "Guardado en la tarjeta real:",
        "pl": "Zapisano na prawdziwej karcie:"
    },
    "lab.m0.liveCurrentPrefix": {
        "fr": "Carte sélectionnée :",
        "de": "Ausgewählte Karte:",
        "es": "Tarjeta seleccionada:",
        "pl": "Wybrana karta:"
    },
    "lab.m1.tryRichFirst": {
        "fr": "Comparer :",
        "de": "Vergleich:",
        "es": "Comparar:",
        "pl": "Porównaj:"
    },
    "lab.m1.vsPlain": {
        "fr": "enrichi vs",
        "de": "formatiert vs",
        "es": "con estilo vs",
        "pl": "styl vs"
    },
    "lab.m1.plainTag": {
        "fr": "brut",
        "de": "rein",
        "es": "limpio",
        "pl": "czysty"
    },
    "lab.clearBox": {
        "fr": "Effacer",
        "de": "Leeren",
        "es": "Limpiar",
        "pl": "Wyczyść"
    },
    "lab.m1.option1Badge": {
        "fr": "Option 1",
        "de": "Option 1",
        "es": "Opción 1",
        "pl": "Opcja 1"
    },
    "lab.m1.option1Context": {
        "fr": "Éditeur :",
        "de": "Im Feld:",
        "es": "Editor:",
        "pl": "W polu:"
    },
    "lab.m1.option2Badge": {
        "fr": "Option 2",
        "de": "Option 2",
        "es": "Opción 2",
        "pl": "Opcja 2"
    },
    "lab.m1.option2Context": {
        "fr": "Carte sélectionnée :",
        "de": "Gewählte Karte:",
        "es": "Tarjeta seleccionada:",
        "pl": "Wybrana karta:"
    },
    "lab.m1.option2Action": {
        "fr": "coller brut direct",
        "de": "direkt ohne Stil",
        "es": "pegar plano directo",
        "pl": "wklej czysty tekst"
    },
    "lab.m1.nowTryPlainHint": {
        "fr": "Stylé ! Essayez en brut",
        "de": "Mit Stil! Jetzt ohne Stil",
        "es": "¡Con estilo! Prueba plano",
        "pl": "Ze stylem! Teraz czysty"
    },
    "lab.m1.livePlaceholder": {
        "fr": "Texte riche prêt ! Essayez l’option 1 ici (⌘V vs ⌃⌘V), ou cliquez une carte en bas et appuyez sur ⇧↩ (option 2)…",
        "de": "Formatierter Text bereit! Hier Option 1 testen (⌘V vs. ⌃⌘V) oder unten eine Karte wählen und ⇧↩ drücken (Option 2)…",
        "es": "¡Texto con formato listo! Prueba aquí la opción 1 (⌘V vs ⌃⌘V) o haz clic en una tarjeta abajo y pulsa ⇧↩ (opción 2)…",
        "pl": "Tekst z formatem gotowy! Wypróbuj tu opcję 1 (⌘V vs ⌃⌘V) lub kliknij kartę na dole i naciśnij ⇧↩ (opcja 2)…"
    },
    "lab.m2.livePromptPrefix": {
        "fr": "Maintenez",
        "de": "Halten Sie",
        "es": "Mantén",
        "pl": "Przytrzymaj"
    },
    "lab.m2.livePromptMid": {
        "fr": "et cliquez plusieurs cartes, puis",
        "de": "und mehrere Karten klicken, dann",
        "es": "y haz clic en varias tarjetas, luego",
        "pl": "i kliknij wiele kart, potem"
    },
    "lab.m2.liveCountZero": {
        "fr": "Sélectionnez-en 2",
        "de": "Mind. 2 wählen",
        "es": "Elige al menos 2",
        "pl": "Wybierz min. 2"
    },
    "lab.m2.liveCountOne": {
        "fr": "1 sélect. · cliquez-en 1 autre",
        "de": "1 gewählt · noch 1 klicken",
        "es": "1 selec. · clic en 1 más",
        "pl": "Wybrano 1 · kliknij jeszcze 1"
    },
    "lab.m2.liveCountNeedMore": {
        "fr": "%lld sélect. (min. 2)",
        "de": "%lld gewählt (mind. 2)",
        "es": "%lld selec. (mín. 2)",
        "pl": "Wybrano %lld (min. 2)"
    },
    "lab.m2.liveSelectionHeader": {
        "fr": "Ordre de sélection",
        "de": "Auswahlreihenfolge",
        "es": "Orden seleccionado",
        "pl": "Kolejność wyboru"
    },
    "lab.m2.liveEmptySelection": {
        "fr": "⌘-cliquez sur les cartes en bas…",
        "de": "Unten Karten mit ⌘ anklicken…",
        "es": "Haz ⌘-clic en las tarjetas de abajo…",
        "pl": "Klikaj karty na dole z klawiszem ⌘…"
    },
    "lab.m2.needTwoWarning": {
        "fr": "⌘-cliquez d’abord sur au moins 2 cartes",
        "de": "Erst mindestens 2 Karten mit ⌘ wählen",
        "es": "Selecciona al menos 2 tarjetas con ⌘",
        "pl": "Najpierw wybierz z ⌘ co najmniej 2 karty"
    },
    "lab.m2.outputHeader": {
        "fr": "Résultat séquentiel",
        "de": "Reihenfolge-Ausgabe",
        "es": "Resultado en orden",
        "pl": "Wynik wklejania"
    },
    "lab.m2.readyPressReturn": {
        "fr": "Prêt ! Appuyez sur Entrée en bas…",
        "de": "Bereit! Unten Eingabe drücken…",
        "es": "¡Listo! Pulsa Intro en el panel…",
        "pl": "Gotowe! Naciśnij Return na dole…"
    },
    "lab.m2.outputPlaceholder": {
        "fr": "Les cartes choisies s’afficheront ici…",
        "de": "Gewählte Karten erscheinen hier der Reihe nach…",
        "es": "Las tarjetas elegidas se pegarán aquí…",
        "pl": "Wybrane karty wkleją się tutaj po kolei…"
    },
    "lab.m3.liveQueueBadge": {
        "fr": "Pile à droite : %lld · %@",
        "de": "Stapel rechts: %lld · %@",
        "es": "Pila derecha: %lld · %@",
        "pl": "Stos po prawej: %lld · %@"
    },
    "lab.m3.copySourceLabel": {
        "fr": "Copier dans la pile :",
        "de": "In Stapel kopieren:",
        "es": "Copiar a la pila:",
        "pl": "Kopiuj do stosu:"
    },
    "lab.m3.pressCmdVHere": {
        "fr": "Cliquez et ⌘V",
        "de": "Klicken & ⌘V",
        "es": "Clic y ⌘V",
        "pl": "Kliknij i ⌘V"
    },
    "lab.axOptionalHint": {
        "fr": "Le collage auto vers d’autres apps requiert Accessibilité.",
        "de": "Auto-Einfügen in andere Apps benötigt Bedienungshilfen.",
        "es": "El pegado automático en otras apps requiere Accesibilidad.",
        "pl": "Automatyczne wklejanie do innych aplikacji wymaga Dostępności."
    },
    "lab.m0.footerTip": {
        "fr": "Astuce : Espace prévisualise aussi les images (avec onglet OCR) et les liens.",
        "de": "Tipp: Leertaste zeigt auch Bilder (inkl. OCR-Text) und Weblinks als Vorschau.",
        "es": "Consejo: Espacio también previsualiza imágenes (con pestaña OCR) y enlaces.",
        "pl": "Wskazówka: Spacja pokazuje też podgląd obrazów (z kartą OCR) oraz linków."
    },
    "lab.m1.footerTip": {
        "fr": "Astuce : ⌃⌘V retire le style une fois sans écraser le presse-papiers enrichi.",
        "de": "Tipp: ⌃⌘V entfernt Stile einmalig; die formatierte Kopie bleibt erhalten.",
        "es": "Consejo: ⌃⌘V quita el formato una vez conservando el portapapeles original.",
        "pl": "Wskazówka: ⌃⌘V usuwa styl jednorazowo, zachowując oryginał w schowku."
    },
    "lab.m2.footerTip": {
        "fr": "Astuce : Après une multi-sélection, ⇧↩ colle tout en texte brut.",
        "de": "Tipp: Nach Mehrfachauswahl fügt ⇧↩ alle Karten als reinen Text ein.",
        "es": "Consejo: Tras elegir varias tarjetas, ⇧↩ las pega todas como texto limpio.",
        "pl": "Wskazówka: Po wybraniu wielu kart ⇧↩ wklei wszystkie jako czysty tekst."
    },
    "lab.m3.footerTip": {
        "fr": "Astuce : Cliquez sur ↑/↓ sur le panneau de droite pour inverser FIFO / LIFO.",
        "de": "Tipp: Mit ↑/↓ im rechten Stapel-Panel wechseln Sie zwischen FIFO und LIFO.",
        "es": "Consejo: Pulsa ↑/↓ en el panel derecho para cambiar entre orden FIFO y LIFO.",
        "pl": "Wskazówka: Kliknij ↑/↓ na prawym panelu stosu, aby przełączyć FIFO / LIFO."
    },
    "onboarding.v2.done.labTitle": {
        "fr": "Découvrir 4 fonctions avancées",
        "de": "4 Profi-Funktionen entdecken",
        "es": "Descubre 4 funciones avanzadas",
        "pl": "Poznaj 4 funkcje zaawansowane"
    },
    "onboarding.v2.done.labSubtitle": {
        "fr": "Pratiquez l’aperçu Espace & ⌘E, le collage brut ⌃⌘V, la multi-sélection ⌘-clic et la pile ⇧⌘C dans les vrais panneaux.",
        "de": "Leertasten-Vorschau & ⌘E, ⌃⌘V ohne Stil, ⌘-Mehrfachauswahl und ⇧⌘C-Stapel direkt in den echten Panels üben.",
        "es": "Practica vista previa con Espacio y ⌘E, texto limpio ⌃⌘V, multiselección ⌘-clic y la pila ⇧⌘C en los paneles reales.",
        "pl": "Przećwicz podgląd Spacją i ⌘E, czysty tekst ⌃⌘V, wielowybór ⌘-klik oraz stos ⇧⌘C w prawdziwych panelach."
    },
    "onboarding.v2.done.labCTA": {
        "fr": "Ouvrir le labo",
        "de": "Labor starten",
        "es": "Abrir lab",
        "pl": "Otwórz lab"
    },
    "whatsNew.v4.badge": {
        "fr": "Mise à jour interactive",
        "de": "Interaktives Funktions-Update",
        "es": "Actualización interactiva",
        "pl": "Interaktywna aktualizacja"
    },
    "whatsNew.v4.title": {
        "fr": "Maîtrisez Paste It directement dans les vrais panneaux",
        "de": "Profi-Workflows direkt in den echten Panels erleben",
        "es": "Domina Paste It directamente en los paneles reales",
        "pl": "Opanuj Paste It bezpośrednio w prawdziwych panelach"
    },
    "whatsNew.v4.subtitle": {
        "fr": "Votre historique et vos réglages sont intacts. Prenez 1 minute pour essayer 4 flux avancés — cliquez sur une carte pour commencer :",
        "de": "Verlauf und Einstellungen bleiben unverändert. Probieren Sie 4 Profi-Workflows in 1 Minute aus — Karte anklicken und direkt loslegen:",
        "es": "Tu historial y ajustes siguen intactos. Dedica 1 minuto a probar 4 flujos avanzados — haz clic en cualquiera para empezar:",
        "pl": "Historia i ustawienia pozostały bez zmian. Poświęć minutę na 4 zaawansowane techniki — kliknij dowolną kartę, aby zacząć:"
    },
    "whatsNew.v4.card1Title": {
        "fr": "Aperçu Espace & édition ⌘E",
        "de": "Leertasten-Vorschau & ⌘E",
        "es": "Vista previa Espacio y edición ⌘E",
        "pl": "Podgląd Spacją i edycja ⌘E"
    },
    "whatsNew.v4.card1Subtitle": {
        "fr": "Affichez une bulle au-dessus de la chronologie et modifiez le texte avec ⌘E.",
        "de": "Inhalt über der Timeline prüfen und vor dem Einfügen mit ⌘E direkt anpassen.",
        "es": "Inspecciona el contenido sobre la línea de tiempo y edítalo al instante con ⌘E.",
        "pl": "Podejrzyj treść nad osią czasu i edytuj tekst przed wklejeniem za pomocą ⌘E."
    },
    "whatsNew.v4.card2Title": {
        "fr": "Collage brut ponctuel",
        "de": "Einmalig ohne Formatierung",
        "es": "Pegado limpio en un paso",
        "pl": "Jednorazowy czysty tekst"
    },
    "whatsNew.v4.card2Subtitle": {
        "fr": "Retirez polices et couleurs une fois tout en gardant le presse-papiers enrichi.",
        "de": "Entfernt Stile für ein Einfügen, während die formatierte Kopie erhalten bleibt.",
        "es": "Elimina fuentes y colores una vez conservando el portapapeles enriquecido.",
        "pl": "Usuń zbędne formatowanie raz, zachowując bogaty oryginał w schowku."
    },
    "whatsNew.v4.card3Title": {
        "fr": "Collage séquentiel ⌘-clic",
        "de": "⌘-Klick Reihenfolge-Einfügen",
        "es": "Pegado en orden con ⌘-clic",
        "pl": "Wklejanie po kolei ⌘-klik"
    },
    "whatsNew.v4.card3Subtitle": {
        "fr": "Sélectionnez plusieurs cartes et appuyez sur Entrée pour tout coller dans l’ordre.",
        "de": "Mehrere Karten auswählen und mit Eingabe gesammelt der Reihe nach einfügen.",
        "es": "Elige varias tarjetas en la línea de tiempo y pulsa Intro para pegarlas en orden.",
        "pl": "Zaznacz kilka kart na osi czasu i naciśnij Return, aby wkleić je po kolei."
    },
    "whatsNew.v4.card4Title": {
        "fr": "File Paste Stack",
        "de": "Einfügestapel-Warteschlange",
        "es": "Cola Paste Stack",
        "pl": "Kolejka Paste Stack"
    },
    "whatsNew.v4.card4Subtitle": {
        "fr": "Collectez plusieurs champs à droite, puis répétez ⌘V pour remplir vos formulaires.",
        "de": "Mehrere Felder rechts sammeln und Formulare durch wiederholtes ⌘V ausfüllen.",
        "es": "Reúne varios datos en el panel lateral y pulsa ⌘V seguidamente para formularios.",
        "pl": "Zbierz wiele pól w bocznym stosie i naciskaj ⌘V, aby wypełniać formularze."
    },
    "whatsNew.v4.replayBasics": {
        "fr": "Revoir les bases (30 s)",
        "de": "30-Sek.-Grundlagen wiederholen",
        "es": "Repasar guía básica (30 s)",
        "pl": "Powtórz podstawy (30 s)"
    },
    "whatsNew.v4.later": {
        "fr": "Plus tard",
        "de": "Später",
        "es": "Más tarde",
        "pl": "Później"
    },
    "whatsNew.v4.tryLabButton": {
        "fr": "Essayer le labo avancé →",
        "de": "Profi-Labor ausprobieren →",
        "es": "Probar laboratorio avanzado →",
        "pl": "Wypróbuj laboratorium →"
    },
    "source.otherDevice": {
        "fr": "Depuis un autre appareil",
        "de": "Von anderem Gerät",
        "es": "Desde otro dispositivo",
        "pl": "Z innego urządzenia"
    },
    "privacy.universalClipboardSection": {
        "fr": "Presse-papiers universel (Handoff)",
        "de": "Allgemeine Zwischenablage (Handoff)",
        "es": "Portapapeles universal (Handoff)",
        "pl": "Uniwersalny schowek (Handoff)"
    },
    "privacy.universalClipboardToggle": {
        "fr": "Capturer le presse-papiers universel d’iPhone et iPad",
        "de": "Allgemeine Zwischenablage von iPhone & iPad erfassen",
        "es": "Capturar el portapapeles universal de iPhone y iPad",
        "pl": "Przechwytuj Uniwersalny schowek z iPhone’a i iPada"
    },
    "privacy.universalClipboardHint": {
        "fr": "Nécessite le même compte Apple, le Wi-Fi, le Bluetooth et Handoff sur les deux appareils.",
        "de": "Erfordert denselben Apple Account sowie WLAN, Bluetooth und Handoff auf beiden Geräten.",
        "es": "Requiere la misma cuenta de Apple, Wi-Fi, Bluetooth y Handoff en ambos dispositivos.",
        "pl": "Wymaga tego samego konta Apple, Wi-Fi, Bluetooth oraz Handoff na obu urządzeniach."
    },
    "privacy.openHandoffSettings": {
        "fr": "AirDrop et Handoff…",
        "de": "AirDrop & Handoff…",
        "es": "AirDrop y Handoff…",
        "pl": "AirDrop i Handoff…"
    },
    "privacy.universalClipboardFooter": {
        "fr": "macOS transmet les copies d’iPhone et d’iPad à proximité via Continuité. Désactivé, Paste It ignore ces éléments sans affecter ⌘V dans les autres apps.",
        "de": "macOS überträgt Kopien von nahen iPhones und iPads per Integration. Wenn deaktiviert, überspringt Paste It entfernte Einträge, ohne ⌘V in anderen Apps zu beeinflussen.",
        "es": "macOS recibe copias cercanas de iPhone y iPad mediante Continuidad. Si se desactiva, Paste It omite los elementos remotos sin afectar ⌘V en otras apps.",
        "pl": "macOS odbiera kopie z pobliskiego iPhone’a i iPada przez ciągłość. Po wyłączeniu Paste It pomija zdalne elementy, nie wpływając na ⌘V w innych aplikacjach."
    },
    "privacy.pasteboardAccessReady": {
        "fr": "Lecture du presse-papiers autorisée",
        "de": "Zugriff auf Zwischenablage erlaubt",
        "es": "Lectura del portapapeles permitida",
        "pl": "Odczyt schowka jest dozwolony"
    },
    "privacy.pasteboardAccessReadyDetail": {
        "fr": "Paste It peut capturer les copies locales et le presse-papiers universel en arrière-plan.",
        "de": "Paste It kann lokale Kopien und die Allgemeine Zwischenablage im Hintergrund erfassen.",
        "es": "Paste It puede capturar copias locales y del portapapeles universal en segundo plano.",
        "pl": "Paste It może przechwytywać w tle lokalne kopie oraz elementy Uniwersalnego schowka."
    },
    "privacy.pasteboardAccessAsk": {
        "fr": "La lecture du presse-papiers demande confirmation",
        "de": "Zugriff auf Zwischenablage fragt nach Bestätigung",
        "es": "La lectura del portapapeles pide confirmación",
        "pl": "Odczyt schowka wymaga potwierdzenia"
    },
    "privacy.pasteboardAccessAskDetail": {
        "fr": "Choisissez Toujours autoriser dans Confidentialité et sécurité → Coller depuis d’autres apps pour éviter les alertes répétées.",
        "de": "Wähle unter Datenschutz & Sicherheit → Aus anderen Apps einsetzen „Immer erlauben“, um wiederholte Nachfragen zu vermeiden.",
        "es": "Elige Permitir siempre en Privacidad y seguridad → Pegar desde otras apps para evitar avisos repetidos.",
        "pl": "Wybierz Zawsze pozwalaj w Prywatność i ochrona → Wklejanie z innych aplikacji, aby uniknąć powtarzających się pytań."
    },
    "privacy.pasteboardAccessDenied": {
        "fr": "Lecture du presse-papiers bloquée par macOS",
        "de": "Zugriff auf Zwischenablage von macOS blockiert",
        "es": "Lectura del portapapeles bloqueada por macOS",
        "pl": "Odczyt schowka jest zablokowany przez macOS"
    },
    "privacy.pasteboardAccessDeniedDetail": {
        "fr": "Autorisez Paste It dans Confidentialité et sécurité → Coller depuis d’autres apps pour capturer les copies locales et Handoff.",
        "de": "Erlaube Paste It unter Datenschutz & Sicherheit → Aus anderen Apps einsetzen, damit lokale und iPhone-Handoff-Kopien erfasst werden.",
        "es": "Permite Paste It en Privacidad y seguridad → Pegar desde otras apps para capturar copias locales y de Handoff.",
        "pl": "Zezwól Paste It w Prywatność i ochrona → Wklejanie z innych aplikacji, aby przechwytywać kopie lokalne i Handoff."
    },
    "privacy.openPasteboardPrivacy": {
        "fr": "Autoriser…",
        "de": "Erlauben…",
        "es": "Permitir…",
        "pl": "Zezwól…"
    },
    "privacy.handoffDesyncTitle": {
        "fr": "Handoff macOS doit être actualisé",
        "de": "macOS-Handoff muss aktualisiert werden",
        "es": "Handoff de macOS necesita actualizarse",
        "pl": "Handoff w macOS wymaga odświeżenia"
    },
    "privacy.handoffDesyncDetail": {
        "fr": "macOS a redémarré son service de presse-papiers en arrière-plan, ce qui interrompt la synchro Mac → iPhone. Désactivez puis réactivez Handoff dans Réglages Système (ou redémarrez le Mac).",
        "de": "macOS hat den Zwischenablagedienst im Hintergrund neu gestartet, wodurch Mac → iPhone pausiert. Schalte Handoff in den Systemeinstellungen kurz aus und wieder ein (oder starte den Mac neu).",
        "es": "macOS reinició el servicio del portapapeles en segundo plano, pausando la sincronización Mac → iPhone. Desactiva y vuelve a activar Handoff en Ajustes del Sistema (o reinicia el Mac).",
        "pl": "macOS uruchomił ponownie usługę schowka w tle, co wstrzymuje synchronizację Mac → iPhone. Wyłącz i włącz Handoff w Ustawieniach systemowych (lub uruchom ponownie Maca)."
    },
    "installLocation.alert.title": {
        "fr": "Déplacer Paste It dans Applications ?",
        "de": "Paste It in „Programme“ bewegen?",
        "es": "¿Mover Paste It a Aplicaciones?",
        "pl": "Przenieść Paste It do Aplikacji?"
    },
    "installLocation.alert.message": {
        "fr": "Paste It s’exécute depuis une image disque ou un dossier temporaire. Déplacez-le maintenant dans Applications pour activer les mises à jour automatiques et l’ouverture à la connexion.",
        "de": "Paste It wird von einem Disk-Image oder einem temporären Ordner ausgeführt. Bewege es jetzt in den Ordner „Programme“, damit automatische Updates und „Beim Anmelden öffnen“ zuverlässig funktionieren.",
        "es": "Paste It se está ejecutando desde una imagen de disco o una carpeta temporal. Muévelo ahora a Aplicaciones para que las actualizaciones automáticas y Abrir al iniciar sesión funcionen correctamente.",
        "pl": "Paste It działa z obrazu dysku lub folderu tymczasowego. Przenieś aplikację teraz do folderu Aplikacje, aby automatyczne aktualizacje i uruchamianie przy logowaniu działały niezawodnie."
    },
    "installLocation.updateBlocked.title": {
        "fr": "Déplacez Paste It dans Applications pour mettre à jour",
        "de": "Zum Aktualisieren Paste It in „Programme“ bewegen",
        "es": "Mueve Paste It a Aplicaciones para actualizar",
        "pl": "Przenieś Paste It do Aplikacji, aby zaktualizować"
    },
    "installLocation.updateBlocked.message": {
        "fr": "Les mises à jour ne peuvent pas être installées depuis une image disque ou un dossier temporaire. Déplacez Paste It dans Applications maintenant pour le rouvrir et activer les mises à jour.",
        "de": "Updates können nicht installiert werden, solange Paste It von einem Disk-Image oder temporären Ordner läuft. Bewege Paste It jetzt in „Programme“, um es neu zu öffnen und Updates zu aktivieren.",
        "es": "No es posible instalar actualizaciones desde una imagen de disco o carpeta temporal. Mueve Paste It a Aplicaciones ahora para reabrirlo y habilitar las actualizaciones.",
        "pl": "Nie można zainstalować aktualizacji podczas działania z obrazu dysku lub folderu tymczasowego. Przenieś Paste It do Aplikacji teraz, aby uruchomić ponownie i włączyć aktualizacje."
    },
    "installLocation.alert.moveToApplications": {
        "fr": "Déplacer dans Applications",
        "de": "In „Programme“ bewegen",
        "es": "Mover a Aplicaciones",
        "pl": "Przenieś do Aplikacji"
    },
    "installLocation.alert.continueAnyway": {
        "fr": "Continuer quand même",
        "de": "Trotzdem fortfahren",
        "es": "Continuar de todos modos",
        "pl": "Kontynuuj mimo to"
    },
    "settings.launchAtLoginMoveHint": {
        "fr": "Déplacez Paste It dans le dossier Applications pour activer l’ouverture à la connexion et les mises à jour automatiques.",
        "de": "Bewege Paste It in den Ordner „Programme“, um „Beim Anmelden öffnen“ und automatische Updates zu aktivieren.",
        "es": "Mueve Paste It a la carpeta Aplicaciones para activar Abrir al iniciar sesión y las actualizaciones automáticas.",
        "pl": "Przenieś Paste It do folderu Aplikacje, aby włączyć uruchamianie przy logowaniu i automatyczne aktualizacje."
    },
    "settings.githubTitle": {
        "fr": "Open source sur GitHub",
        "de": "Open Source auf GitHub",
        "es": "Código abierto en GitHub",
        "pl": "Open source na GitHubie"
    },
    "settings.githubSubtitle": {
        "fr": "Licence MIT · Ajoutez une étoile ou signalez un problème",
        "de": "MIT-Lizenz · Gib dem Repo einen Stern oder melde ein Problem",
        "es": "Licencia MIT · Dale una estrella o informa de un problema",
        "pl": "Licencja MIT · Dodaj gwiazdkę lub zgłoś problem"
    },
    "settings.starOnGitHub": {
        "fr": "Star sur GitHub",
        "de": "Star auf GitHub",
        "es": "Star en GitHub",
        "pl": "Gwiazdka na GitHubie"
    },
    "settings.shortcut.pressKeys": {
        "fr": "Appuyez sur le raccourci…",
        "de": "Tastenkombination drücken…",
        "es": "Pulsa el atajo…",
        "pl": "Naciśnij skrót…"
    },
    "settings.shortcut.clickToRecord": {
        "fr": "Cliquer pour modifier le raccourci",
        "de": "Zum Ändern klicken",
        "es": "Haz clic para cambiar el atajo",
        "pl": "Kliknij, aby zmienić skrót"
    },
    "settings.shortcut.escToCancel": {
        "fr": "Appuyez sur Échap pour annuler",
        "de": "Esc zum Abbrechen drücken",
        "es": "Pulsa Esc para cancelar",
        "pl": "Naciśnij Esc, aby anulować"
    },
    "settings.shortcut.resetOne": {
        "fr": "Rétablir le raccourci par défaut",
        "de": "Standardkürzel wiederherstellen",
        "es": "Restaurar atajo predeterminado",
        "pl": "Przywróć domyślny skrót"
    },
    "settings.shortcut.resetAll": {
        "fr": "Rétablir les défauts",
        "de": "Standards wiederherstellen",
        "es": "Restaurar valores predeterminados",
        "pl": "Przywróć domyślne"
    },
    "settings.shortcut.error.missingModifier": {
        "fr": "Incluez ⌘, ⌃ ou ⌥ (ou une touche F1–F20).",
        "de": "Nutze ⌘, ⌃ oder ⌥ (oder eine Funktionstaste F1–F20).",
        "es": "Incluye ⌘, ⌃ u ⌥ (o una tecla F1–F20).",
        "pl": "Użyj ⌘, ⌃ lub ⌥ (albo klawisza funkcyjnego F1–F20)."
    },
    "settings.shortcut.error.unsupportedKey": {
        "fr": "Cette touche ne peut pas servir de raccourci global.",
        "de": "Diese Taste kann nicht als globales Kürzel verwendet werden.",
        "es": "Esta tecla no se puede usar como atajo global.",
        "pl": "Ten klawisz nie może być skrótem globalnym."
    },
    "settings.shortcut.error.reserved": {
        "fr": "Ce raccourci est réservé par macOS ou l’édition standard.",
        "de": "Dieses Kürzel ist für macOS oder Standardbearbeitung reserviert.",
        "es": "Este atajo está reservado por macOS o la edición estándar.",
        "pl": "Ten skrót jest zarezerwowany przez macOS lub standardową edycję."
    },
    "settings.shortcut.error.conflict": {
        "fr": "Déjà utilisé par « %@ ». Choisissez un autre raccourci.",
        "de": "Bereits von „%@“ verwendet. Wähle ein anderes Kürzel.",
        "es": "Ya lo usa «%@». Elige otro atajo.",
        "pl": "Ten skrót jest już używany przez „%@”. Wybierz inny."
    },
    "settings.shortcut.error.registerFailed": {
        "fr": "Impossible d’enregistrer ce raccourci (peut-être utilisé par macOS ou une autre app). %@ conservé.",
        "de": "Kürzel konnte nicht registriert werden (evtl. von macOS oder einer anderen App belegt). %@ behalten.",
        "es": "No se pudo registrar el atajo (puede estar en uso por macOS u otra app). Se mantiene %@.",
        "pl": "Nie można zarejestrować skrótu (może być zajęty przez macOS lub inną aplikację). Zachowano %@."
    },
    "settings.plainTextFootnoteDynamic": {
        "fr": "%@ colle une fois en texte brut, puis restaure le presse-papiers d’origine (Accessibilité requise pour le collage automatique). Dans la chronologie, ⇧↩ colle la sélection en texte brut.",
        "de": "%@ fügt einmal als reinen Text ein und stellt dann die ursprüngliche Zwischenablage wieder her (Bedienungshilfen für automatisches Einfügen nötig). In der Zeitleiste fügt ⇧↩ die Auswahl als reinen Text ein.",
        "es": "%@ pega una vez como texto sin formato y restaura el portapapeles original (requiere Accesibilidad para pegar automáticamente). En la cronología, ⇧↩ pega la selección sin formato.",
        "pl": "%@ wkleja raz jako zwykły tekst i przywraca oryginalny schowek (automatyczne wklejanie wymaga Dostępności). Na osi czasu ⇧↩ wkleja zaznaczenie jako zwykły tekst."
    },
    "settings.stackFootnoteDynamic": {
        "fr": "%@ ouvre ou ferme la pile de collage. Tant qu’elle contient des éléments, ⌘V dans n’importe quelle app colle le suivant (Accessibilité requise). Les contrôles sont dans le panneau de pile et le menu ⋯.",
        "de": "%@ öffnet oder schließt den Einfüge-Stapel. Solange Einträge vorhanden sind, fügt ⌘V in jeder App den nächsten ein (Bedienungshilfen nötig). Die Steuerung befindet sich im Stapel-Fenster und im ⋯-Menü.",
        "es": "%@ abre o cierra la pila de pegado. Mientras tenga elementos, ⌘V en cualquier app pega el siguiente (requiere Accesibilidad). Los controles están en el panel de la pila y en el menú ⋯.",
        "pl": "%@ otwiera lub zamyka stos wklejania. Gdy stos zawiera elementy, ⌘V w dowolnej aplikacji wkleja kolejny (wymaga Dostępności). Sterowanie znajduje się w panelu stosu i menu ⋯."
    },
    "settings.guidePracticeSubtitleDynamic": {
        "fr": "Testez la copie, l’ouverture avec %@ et le collage dans une zone d’essai.",
        "de": "Kopieren, %@ und Einfügen direkt im Übungsfeld ausprobieren.",
        "es": "Prueba copiar, abrir con %@ y pegar en un cuadro de práctica real.",
        "pl": "Wypróbuj kopiowanie, %@ i wklejanie w polu ćwiczeń na żywo."
    },
    "stack.closeHelpDynamic": {
        "fr": "Fermer la pile de collage (%@)",
        "de": "Einfüge-Stapel schließen (%@)",
        "es": "Cerrar pila de pegado (%@)",
        "pl": "Zamknij stos wklejania (%@)"
    },
    "onboarding.v2.open.subtitleDynamic": {
        "fr": "Votre curseur clignote dans la zone de saisie. Appuyez sur %@ pour afficher Paste It.",
        "de": "Der Cursor blinkt im Eingabefeld. Drücke %@, um Paste It zu öffnen.",
        "es": "El cursor parpadea en el cuadro de texto. Pulsa %@ para abrir Paste It.",
        "pl": "Kursor miga w polu tekstowym. Naciśnij %@, aby otworzyć Paste It."
    },
    "onboarding.v2.done.subtitleDynamic": {
        "fr": "Copié, ouvert avec %@ et collé. Paste It reste discret dans votre barre des menus.",
        "de": "Kopiert, mit %@ geöffnet und eingefügt. Paste It läuft ruhig in deiner Menüleiste.",
        "es": "Copiado, abierto con %@ y pegado. Paste It funciona discretamente en la barra de menús.",
        "pl": "Skopiowano, otwarto przez %@ i wklejono. Paste It działa dyskretnie w pasku menu."
    },
    "onboarding.v2.open.inlinePromptDynamic": {
        "fr": "Appuyez maintenant sur %@ pour ouvrir Paste It :",
        "de": "Drücke jetzt %@, um Paste It zu öffnen:",
        "es": "Ahora pulsa %@ para abrir Paste It:",
        "pl": "Teraz naciśnij %@, aby otworzyć Paste It:"
    },
    "onboarding.v2.focus.inlineBeforeFocusDynamic": {
        "fr": "Après avoir cliqué dans la zone ci-dessus, appuyez sur %@ :",
        "de": "Klicke oben ins Eingabefeld und drücke dann %@:",
        "es": "Tras hacer clic en el cuadro de arriba, pulsa %@:",
        "pl": "Po kliknięciu pola powyżej naciśnij %@:"
    },
    "onboarding.v2.open.conflictDynamic": {
        "fr": "%@ est peut-être déjà utilisé par une autre app.",
        "de": "%@ wird möglicherweise von einer anderen App verwendet.",
        "es": "Puede que otra app esté usando %@.",
        "pl": "Skrót %@ może być używany przez inną aplikację."
    },
    "settings.tab.shortcuts": {
        "fr": "Raccourcis",
        "de": "Kurzbefehle",
        "es": "Atajos",
        "pl": "Skróty"
    },
    "settings.shortcuts.globalHeader": {
        "fr": "Raccourcis globaux",
        "de": "Globale Kurzbefehle",
        "es": "Atajos globales",
        "pl": "Skróty globalne"
    },
    "settings.shortcuts.inAppHeader": {
        "fr": "Chronologie et menu",
        "de": "Zeitleiste & Menü",
        "es": "Cronología y menú",
        "pl": "Oś czasu i menu"
    },
    "settings.shortcuts.quickPaste": {
        "fr": "Coller l’élément 1–9",
        "de": "Eintrag 1–9 einfügen",
        "es": "Pegar elemento 1–9",
        "pl": "Wklej element 1–9"
    },
    "settings.shortcuts.plainPasteSelected": {
        "fr": "Coller la sélection en texte brut",
        "de": "Auswahl als reinen Text einfügen",
        "es": "Pegar selección sin formato",
        "pl": "Wklej zaznaczenie jako zwykły tekst"
    },
    "settings.shortcuts.quickPreview": {
        "fr": "Aperçu rapide",
        "de": "Schnellvorschau",
        "es": "Vista previa rápida",
        "pl": "Szybki podgląd"
    },
    "settings.shortcuts.editClip": {
        "fr": "Modifier l’élément sélectionné",
        "de": "Ausgewählten Eintrag bearbeiten",
        "es": "Editar elemento seleccionado",
        "pl": "Edytuj zaznaczony element"
    },
    "settings.shortcuts.searchHistory": {
        "fr": "Rechercher dans l’historique",
        "de": "Verlauf durchsuchen",
        "es": "Buscar en el historial",
        "pl": "Szukaj w historii"
    },
    "settings.shortcuts.undoRemoval": {
        "fr": "Annuler la suppression",
        "de": "Löschen rückgängig machen",
        "es": "Deshacer eliminación",
        "pl": "Cofnij usunięcie"
    },
    "settings.shortcut.edit": {
        "fr": "Modifier",
        "de": "Bearbeiten",
        "es": "Editar",
        "pl": "Edytuj"
    },
    "settings.shortcuts.globalHint": {
        "fr": "Cliquez sur Modifier pour enregistrer un nouveau raccourci.",
        "de": "Klicke auf Bearbeiten, um einen neuen Kurzbefehl aufzuzeichnen.",
        "es": "Haz clic en Editar para grabar un nuevo atajo.",
        "pl": "Kliknij Edytuj, aby nagrać nową kombinację."
    },
    "settings.shortcuts.inAppFooter": {
        "fr": "Raccourcis intégrés pour parcourir, prévisualiser et modifier les éléments.",
        "de": "Integrierte Kurzbefehle zum Durchsuchen, Ansehen und Bearbeiten.",
        "es": "Atajos integrados para explorar, previsualizar y editar elementos.",
        "pl": "Wbudowane skróty do przeglądania, podglądu i edycji elementów."
    },
    "time.justNow": {
        "fr": "À l’instant",
        "de": "Gerade eben",
        "es": "Ahora mismo",
        "pl": "Przed chwilą"
    },
    "time.minutesAgo": {
        "fr": "il y a %lld min",
        "de": "vor %lld Min.",
        "es": "hace %lld min",
        "pl": "%lld min temu"
    },
    "time.hoursAgo": {
        "fr": "il y a %lld h",
        "de": "vor %lld Std.",
        "es": "hace %lld h",
        "pl": "%lld godz. temu"
    },
    "time.daysAgo": {
        "fr": "il y a %lld j",
        "de": "vor %lld T.",
        "es": "hace %lld d",
        "pl": "%lld dn. temu"
    }
})


def merge_batch2(strings: dict[str, dict[str, str]]) -> dict[str, dict[str, str]]:
    merged = {key: dict(locs) for key, locs in strings.items()}
    missing = set(merged) - set(BATCH2)
    if missing:
        raise SystemExit(f"Missing batch-2 translations for: {sorted(missing)}")
    extra = set(BATCH2) - set(merged)
    if extra:
        raise SystemExit(f"Unknown batch-2 keys: {sorted(extra)}")
    for key, locs in BATCH2.items():
        merged[key].update(locs)
    return merged
