import fitz  # PyMuPDF

# Load PDF
doc = fitz.open("Brunner_MedicalSurgical.pdf")  # change filename accordingly

# Extract and save text
with open("brunner_text.txt", "w", encoding="utf-8") as output:
    for i, page in enumerate(doc):
        text = page.get_text()
        output.write(f"\n\n--- Page {i+1} ---\n{text}")


