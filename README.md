MFS Intelligent Loan Assessment & Management System

Run the SWI-Prolog HTTP server:

```bash
swipl -s main.pl -g start_server
```

Server listens on port 8080. Frontend available at `http://localhost:8080/`.

This implementation uses JSON files for persistence under `data/` and a small SWI-Prolog HTTP stack.
