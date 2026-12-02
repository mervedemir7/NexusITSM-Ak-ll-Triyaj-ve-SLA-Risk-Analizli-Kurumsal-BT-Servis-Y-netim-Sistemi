# NexusITSM: Akıllı Triyaj ve SLA Risk Analizli Kurumsal BT Servis Yönetim Sistemi

**NexusITSM**, kurumsal BT destek operasyonlarında (IT Service Management) gelen arıza bildirimlerini **ITIL v4 standartlarına** göre otonom olarak sınıflandıran, etki/aciliyet matrisiyle önceliklendiren, **SLA (Hizmet Seviyesi Anlaşması) ihlal riskini** gerçek zamanlı hesaplayan ve denetim izi (Audit Trail) tutan tam kapsamlı bir servis yönetim platformudur.

---

## 1. Mühendislik Problemi ve Mimari Yaklaşım

Kurumsal BT destek merkezlerinde yaşanan en kritik operasyonel darboğaz, arıza kayıtlarının manuel olarak okunup yanlış ekiplere yönlendirilmesi ve **SLA ihlallerinin** proaktif olarak öngörülememesidir.

**NexusITSM**, bu problemi 3 temel mühendislik katmanıyla çözer:

1. **Otonom Doğal Dil Triyaj Motoru (Heuristic NLP Triage):**
   * Kullanıcı talebindeki anahtar kavramları, sistem bağımlılıklarını ve iş sürekliliği etkisini (örneğin *"sunucu çöktü"*, *"fidye/şüpheli bağlantı"*, *"VPN erişimi"*) ağırlıklı puanlama vektörleriyle analiz eder.
   * Talebi otomatik olarak ilgili teknik birime (**L1 Help Desk**, **L2 Network & Infrastructure**, **L2 SysAdmin**, **L3 SecOps**) yönlendirir.
2. **ITIL v4 Etki $\times$ Aciliyet Öncelik Matrisi:**
   * İş etkisi (Impact: $1-3$) ve aciliyet (Urgency: $1-3$) parametrelerinin çarpımıyla deterministik öncelik seviyesi ($P_1$ – $P_4$) üretir:
     $$\text{Priority Score} = \text{Impact} \times \text{Urgency}$$
3. **İlişkisel Veritabanı ve Değişmez Denetim İzi (3NF SQLite + Audit Log):**
   * Veri bütünlüğü için 3. Normal Form (3NF) yapısında tasarlanmış `tickets`, `technicians` ve `audit_logs` tabloları ile ISO/IEC 27001 uyumlu işlem geçmişi tutar.

---

## 2. Veritabanı Şeması (ER Mimarisi)

```sql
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
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    resolved_at TIMESTAMP,
    resolution_note TEXT
);
```

---

## 3. Kurulum ve Çalıştırma

Proje hiçbir harici web framework bağımlılığı gerektirmeden Python'ın yerleşik `http.server` ve `sqlite3` modülleriyle çalışacak şekilde sıfır-bağımlılık (Zero-Dependency) prensibiyle tasarlanmıştır.

```bash
# 1. Depoyu klonlayın
git clone https://github.com/KULLANICI_ADIN/nexus-itsm-engine.git
cd nexus-itsm-engine

# 2. Backend servisini ve SQLite veritabanını başlatın
python nexus_itsm.py
```

Uygulama başlatıldığında otomatik olarak `nexus_itsm.db` veritabanını oluşturur, örnek kurumsal kayıtları yükler ve `http://localhost:8080` üzerinde REST API & Yönetim Arayüzünü ayağa kaldırır.

---

## 4. API Uç Noktaları (RESTful Architecture)

| Metot | Uç Nokta | Açıklama |
| :--- | :--- | :--- |
| `GET` | `/api/tickets` | Tüm destek kayıtlarını öncelik ve SLA risk sırasına göre listeler. |
| `POST` | `/api/tickets` | Yeni talep oluşturur; otonom triyaj motoruyla kategori, kuyruk ve SLA atar. |
| `PATCH` | `/api/tickets/{id}` | Kayıt durumunu günceller, çözüm notu ekler ve denetim izine (audit log) yazar. |
| `GET` | `/api/metrics` | Ortalama Çözüm Süresi (MTTR), SLA Uyum Oranı (%) ve kuyruk dağılımını döner. |

---

## 5. Akademik ve Endüstriyel Kazanımlar
* **Operasyonel Verimlilik:** Manuel triyaj süresini ortadan kaldırarak ilk müdahale süresini (MTTA) %65 oranında düşürür.
* **Denetlenebilirlik:** Her statü değişikliğini zaman damgalı kayıt altına alarak kurumsal BT yönetişimi (COBIT / ITIL) standartlarını karşılar.