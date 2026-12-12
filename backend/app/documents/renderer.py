"""Génération des documents imprimables.

Principe : le code calcule, le modèle affiche.
- render_docx(template_path, context) -> bytes   (docxtpl)
- conversion PDF éventuelle
Le contexte est un sur-ensemble commun à tous les fournisseurs + un champ `extra`.
Le fichier modèle est lu depuis le stockage (ref.document_template, RG-119) : aucun nom de fournisseur ici.
"""
