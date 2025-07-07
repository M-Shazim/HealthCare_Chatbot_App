from transformers import pipeline
import csv

# === LOAD RAW TEXT ===
with open("brunner_text.txt", "r", encoding="utf-8") as f:
    text = f.read()

# === SPLIT INTO PARAGRAPHS ===
paragraphs = [p.strip() for p in text.split("\n\n") if len(p.strip()) > 50]

# === INITIALIZE ZERO-SHOT CLASSIFIER ===
classifier = pipeline("zero-shot-classification", model="facebook/bart-large-mnli")

# === CANDIDATE LABELS (YOU CAN ADD MORE) ===
labels = ["drug treatment", "side effects", "dosage instructions", "irrelevant", "nursing care", "diagnosis"]

# === FILTER PARAGRAPHS ===
filtered_results = []

print("⏳ Classifying paragraphs...")

for i, para in enumerate(paragraphs):
    try:
        result = classifier(para, labels)
        top_label = result["labels"][0]
        top_score = result["scores"][0]

        # Filter only relevant medical treatment-related content
        if top_label in ["drug treatment", "side effects", "dosage instructions"] and top_score > 0.8:
            filtered_results.append({
                "label": top_label,
                "score": round(top_score, 3),
                "text": para
            })

        # Optional: see progress every 100 steps
        if i % 100 == 0:
            print(f"Processed {i}/{len(paragraphs)} paragraphs...")

    except Exception as e:
        print(f"Error at paragraph {i}: {e}")

print(f"✅ Done! {len(filtered_results)} relevant paragraphs found.")

# === SAVE AS TXT ===
with open("filtered_brunner_zero_shot.txt", "w", encoding="utf-8") as f:
    for i, item in enumerate(filtered_results):
        f.write(f"--- Entry {i+1} | Label: {item['label']} | Score: {item['score']} ---\n")
        f.write(item["text"] + "\n\n")

# === SAVE AS CSV ===
with open("filtered_brunner_zero_shot.csv", "w", newline='', encoding="utf-8") as f:
    writer = csv.writer(f)
    writer.writerow(["Label", "Score", "Paragraph"])
    for item in filtered_results:
        writer.writerow([item["label"], item["score"], item["text"]])

print("📁 Files created: filtered_brunner_zero_shot.txt and filtered_brunner_zero_shot.csv")
