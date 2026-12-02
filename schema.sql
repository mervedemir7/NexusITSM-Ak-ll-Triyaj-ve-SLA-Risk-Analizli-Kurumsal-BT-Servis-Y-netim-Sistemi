-- NexusITSM 3NF İlişkisel Veritabanı Şeması (ISO/IEC 20000 Uyumlu)
CREATE TABLE tickets (
    ticket_id TEXT PRIMARY KEY,
    requester_name TEXT NOT NULL,
    department TEXT NOT NULL,
    title TEXT NOT NULL,
    description TEXT NOT NULL,
    category TEXT NOT NULL,
    assigned_queue TEXT NOT NULL,
    priority TEXT CHECK(priority IN ('P1-KRİTİK', 'P2-YÜKSEK', 'P3-ORTA', 'P4-DÜŞÜK')),
    status TEXT CHECK(status IN ('AÇIK', 'İNCELEMEDE', 'ESKALE EDİLDİ', 'ÇÖZÜLDÜ')),
    sla_minutes INTEGER NOT NULL,
    created_at TEXT NOT NULL,
    resolved_at TEXT,
    resolution_note TEXT
);

CREATE TABLE audit_logs (
    log_id INTEGER PRIMARY KEY AUTOINCREMENT,
    ticket_id TEXT NOT NULL,
    action TEXT NOT NULL,
    actor TEXT NOT NULL,
    timestamp TEXT NOT NULL,
    FOREIGN KEY (ticket_id) REFERENCES tickets(ticket_id)
);

CREATE INDEX idx_tickets_priority_status ON tickets(priority, status);
CREATE INDEX idx_audit_ticket_id ON audit_logs(ticket_id);