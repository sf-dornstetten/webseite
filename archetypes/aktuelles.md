---
title: "{{ replace .File.ContentBaseName "-" " " | title }}"
date: {{ .Date.Format "2006-01-02" }}
# Ab diesem Datum wird der Beitrag automatisch nicht mehr veröffentlicht.
# Zeile löschen, wenn der Beitrag dauerhaft bleiben soll.
expiryDate: {{ (.Date.AddDate 0 3 0).Format "2006-01-02" }}
---
Text hier schreiben …
