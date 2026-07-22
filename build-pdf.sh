#!/bin/bash
# Build script: Markdown → HTML → PDF
# Uses Pandoc for MD→HTML and WeasyPrint for HTML→PDF

set -e

PROJECT_DIR="$(cd "$(dirname "$0")" && pwd)"
DOCS_DIR="$PROJECT_DIR/docs"
DIAGRAMS_DIR="$PROJECT_DIR/diagrams"
IMAGES_DIR="$DOCS_DIR/imagenes"
OUTPUT_HTML="$DOCS_DIR/arquitectura-bp.html"
OUTPUT_PDF="$DOCS_DIR/arquitectura-bp.pdf"
CSS="$DOCS_DIR/style.css"

echo "=== Generando PDF: Arquitectura de Solución BP ==="
echo ""

# Step 1: Check diagram availability
echo "[1/3] Verificando diagramas..."
for drawio in "$DIAGRAMS_DIR"/*.drawio; do
  if [ -f "$drawio" ]; then
    base=$(basename "$drawio" .drawio)
    if [ -f "$IMAGES_DIR/${base}.drawio.svg" ]; then
      echo "  ✓ ${base}.drawio.svg encontrado en imagenes/"
    elif [ -f "$DIAGRAMS_DIR/${base}.png" ]; then
      echo "  ✓ ${base}.png encontrado en diagrams/"
    else
      echo "  ⚠ ${base} — no se encontró imagen, se usará placeholder"
    fi
  fi
done

# Step 2: Convert Markdown to HTML with Pandoc
echo "[2/3] Convirtiendo Markdown → HTML con Pandoc..."
(cd "$DOCS_DIR" && pandoc arquitectura-bp.md \
  --from=markdown \
  --to=html5 \
  --standalone \
  --toc \
  --toc-depth=3 \
  --css="style.css" \
  --metadata title="Arquitectura de Solución — Banca por Internet BP" \
  --metadata author="Esteban Nicolas Inchiglema Romero" \
  --metadata date="Julio 2026" \
  --embed-resources \
  -o "$OUTPUT_HTML")

echo "  ✓ HTML generado: $OUTPUT_HTML"

# Step 3: Convert HTML to PDF with WeasyPrint
echo "[3/3] Convirtiendo HTML → PDF con WeasyPrint..."
DYLD_FALLBACK_LIBRARY_PATH=/opt/homebrew/lib weasyprint "$OUTPUT_HTML" "$OUTPUT_PDF" --stylesheet "$CSS"

echo ""
echo "=== PDF generado exitosamente ==="
echo "  → $OUTPUT_PDF"
echo ""
ls -lh "$OUTPUT_PDF"
