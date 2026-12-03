# Persian authorship attribution

[![Python 3.7–3.9](https://img.shields.io/badge/python-3.7%E2%80%933.9-176B70?style=flat-square)](requirements.txt)
[![PyTorch](https://img.shields.io/badge/PyTorch-1.10-555?style=flat-square)](requirements.txt)
[![License: MIT](https://img.shields.io/badge/license-MIT-555?style=flat-square)](LICENSE)

Who wrote this text? A closed-set authorship attribution system for Persian: given a passage, it
ranks the known authors by how likely each is to have written it. It covers training, evaluation and
two serving paths: a message-queue worker and an HTTP endpoint.

## Model

```mermaid
flowchart LR
    T[Persian text] --> H[hazm tokeniser]
    H --> W[CBOW word embeddings<br/>300-d, fine-tuned]
    W --> D[3 densely connected<br/>BiLSTM layers]
    D --> A[Structured self-attention<br/>30 heads]
    A --> O[Softmax over authors]
```

- **Densely connected BiLSTMs** (Ding et al., 2018): each layer reads the outputs of all layers
  below it, so stylistic cues at several depths reach the classifier.
- **Structured self-attention** (Lin et al., 2017; d<sub>a</sub> = 350, r = 30) gives 30 weighted views
  of the passage, which also show which words drove a prediction.
- Optional character-level input (`--use_char`) for spelling and morphology.

An earlier variant with multilingual BERT / mT5 encoders in PyTorch Lightning is on the
[`add_final_version`](https://github.com/MaryamNajafiAI/Author_Attribution/tree/add_final_version) branch.

## Training and evaluation

```bash
python3.9 -m venv .venv && source .venv/bin/activate
pip install -r requirements.txt
python src/run.py
```

Training uses Adam (learning rate 5e-4), class-weighted cross-entropy, batch size 16, 15 epochs and
dropout 0.3. Every epoch reports accuracy, top-3 and top-5 accuracy, per-author precision, recall and
F1, and weighted F1; the checkpoint with the lowest validation loss is kept.

The data is not included: CSV files of texts with their authors (news posts by default; the
configuration also covers tweets and novels) and pretrained Persian CBOW embeddings. Set their paths
in [`src/author_attribution/config/config.py`](src/author_attribution/config/config.py).

## Serving

| Path | What it does |
|---|---|
| `src/app.py` | RabbitMQ RPC worker; the `Dockerfile` packages it with the trained model |
| `src/flask_api.py` | HTTP endpoint for manual checks: `POST {"text": "..."}` returns `{"author_name": "..."}` |
| `src/model_inference.py` | Loads the model and vocabulary and predicts one author per text |

## License

MIT. Built by [Maryam Najafi](https://maryamnajafiai.github.io).
