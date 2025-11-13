# 📅 **Timetable Data in Database**

Here's the complete timetable data that was imported into your database during the app initialization:

---

## 📊 **Current Timetable Entries**

The database contains **14 timetable entries** across **6 days** (Monday-Saturday). Here they are organized by day:

---

### **📋 Monday Schedule**
| Time | Subject | Class Type | Duration |
|------|---------|------------|----------|
| **9:00AM - 12:00PM** | UI/UX | PR (Practical) | **3 hours** |
| **1:20PM - 2:20PM** | Mentor | - | **1 hour** |
| **2:20PM - 4:20PM** | SET | PR_C (Practical) | **2 hours** |

---

### **📋 Tuesday Schedule**
| Time | Subject | Class Type | Duration |
|------|---------|------------|----------|
| **9:00AM - 12:00PM** | Flutter | PR (Practical) | **3 hours** |
| **1:20PM - 3:20PM** | Flutter | PR (Practical) | **2 hours** |

---

### **📋 Wednesday Schedule**
| Time | Subject | Class Type | Duration |
|------|---------|------------|----------|
| **9:00AM - 12:00PM** | UI/UX | PR (Practical) | **3 hours** |
| **1:20PM - 2:20PM** | UI/UX | TUT (Tutorial) | **1 hour** |
| **2:20PM - 4:20PM** | DT | C (Course) | **2 hours** |

---

### **📋 Thursday Schedule**
| Time | Subject | Class Type | Duration |
|------|---------|------------|----------|
| **9:00AM - 11:00AM** | DYMOLA | C (Course) | **2 hours** |
| **11:00AM - 12:00PM** | SET | TUT_C (Tutorial) | **1 hour** |
| **1:20PM - 4:20PM** | T&P (3168-CC) / Aptitude | - | **3 hours** |

---

### **📋 Friday Schedule**
| Time | Subject | Class Type | Duration |
|------|---------|------------|----------|
| **9:00AM - 12:00PM** | Flutter | PR (Practical) | **3 hours** |
| **1:20PM - 4:20PM** | T&P (3168-CC) / Softskills | - | **3 hours** |

---

### **📋 Saturday Schedule**
| Time | Subject | Class Type | Duration |
|------|---------|------------|----------|
| **9:00AM - 11:00AM** | Flutter | TUT (Tutorial) | **2 hours** |
| **1:20PM - 3:20PM** | SET | PR_C (Practical) | **2 hours** |

---

## 🎯 **Multi-Block Classes (Spanning Multiple Time Slots)**

The following classes span multiple time periods and will be **combined into single wide cells** in the timetable:

### **3-Hour Classes:**
- **Monday: UI/UX (9:00AM-12:00PM)** - Spans 3 time slots
- **Tuesday: Flutter (9:00AM-12:00PM)** - Spans 3 time slots
- **Wednesday: UI/UX (9:00AM-12:00PM)** - Spans 3 time slots
- **Friday: Flutter (9:00AM-12:00PM)** - Spans 3 time slots
- **Thursday: T&P (1:20PM-4:20PM)** - Spans 3 time slots
- **Friday: T&P (1:20PM-4:20PM)** - Spans 3 time slots

### **2-Hour Classes:**
- **Monday: SET (2:20PM-4:20PM)** - Spans 2 time slots
- **Tuesday: Flutter (1:20PM-3:20PM)** - Spans 2 time slots
- **Wednesday: DT (2:20PM-4:20PM)** - Spans 2 time slots
- **Thursday: DYMOLA (9:00AM-11:00AM)** - Spans 2 time slots
- **Saturday: Flutter (9:00AM-11:00AM)** - Spans 2 time slots
- **Saturday: SET (1:20PM-3:20PM)** - Spans 2 time slots

### **1-Hour Classes:**
- **Monday: Mentor (1:20PM-2:20PM)** - Single slot
- **Wednesday: UI/UX (1:20PM-2:20PM)** - Single slot
- **Thursday: SET (11:00AM-12:00PM)** - Single slot

---

## 📊 **Time Slot Mapping**

The database entries will be mapped to the **7 fixed time slots** as follows:

| Database Time | Maps to Fixed Slot | Slot Position |
|---------------|-------------------|---------------|
| **9:00AM - 10:00AM** | 9:00AM - 10:00AM | **Slot 1** |
| **10:00AM - 11:00AM** | 10:00AM - 11:00AM | **Slot 2** |
| **11:00AM - 12:00PM** | 11:10AM - 12:10PM | **Slot 3** |
| **12:00PM - 1:20PM** | 12:10PM - 1:20PM (Lunch) | **Slot 4** |
| **1:20PM - 2:20PM** | 1:20PM - 2:20PM | **Slot 5** |
| **2:20PM - 3:20PM** | 2:20PM - 3:20PM | **Slot 6** |
| **3:20PM - 4:20PM** | 3:20PM - 4:20PM | **Slot 7** |

---

## 🎨 **How This Displays in Timetable**

### **Example: Monday**
```
┌──────────┬──────────┬──────────┬──────────┬──────────┬──────────┬──────────┬──────────┐
│   Days   │  9-10AM  │ 10-11AM  │11:10AM-  │12:10PM-  │ 1:20PM-  │ 2:20PM-  │ 3:20PM-  │
│          │          │          │ 12:10PM  │ 1:20PM   │ 2:20PM   │ 3:20PM   │ 4:20PM   │
│          │          │          │          │ (Lunch)  │          │          │          │
├──────────┼──────────┼──────────┼──────────┼──────────┼──────────┼──────────┼──────────┤
│  Monday  │        UI/UX (PR)        │          │          │    Mentor    │   SET (PR_C)   │
│          │    (9:00AM - 12:00PM)    │          │          │ 1:20-2:20PM  │  2:20-4:20PM   │
└──────────┴──────────┴──────────┴──────────┴──────────┴──────────┴──────────┴──────────┘
```

### **Example: Tuesday**
```
┌──────────┬──────────┬──────────┬──────────┬──────────┬──────────┬──────────┬──────────┐
│ Tuesday  │     Flutter (PR)     │          │          │       Flutter (PR)      │          │
│          │  (9:00AM - 12:00PM)  │          │          │     (1:20PM - 3:20PM)    │          │
└──────────┴──────────┴──────────┴──────────┴──────────┴──────────┴──────────┴──────────┘
```

---

## 📋 **Database Entry Details**

Here's the raw data structure from the database:

```json
[
  {"day": "Monday", "startTime": "9:00AM", "endTime": "12:00PM", "subjectName": "UI/UX", "classType": "PR"},
  {"day": "Monday", "startTime": "1:20PM", "endTime": "2:20PM", "subjectName": "Mentor", "classType": null},
  {"day": "Monday", "startTime": "2:20PM", "endTime": "4:20PM", "subjectName": "SET", "classType": "PR_C"},
  {"day": "Tuesday", "startTime": "9:00AM", "endTime": "12:00PM", "subjectName": "Flutter", "classType": "PR"},
  {"day": "Tuesday", "startTime": "1:20PM", "endTime": "3:20PM", "subjectName": "Flutter", "classType": "PR"},
  {"day": "Wednesday", "startTime": "9:00AM", "endTime": "12:00PM", "subjectName": "UI/UX", "classType": "PR"},
  {"day": "Wednesday", "startTime": "1:20PM", "endTime": "2:20PM", "subjectName": "UI/UX", "classType": "TUT"},
  {"day": "Wednesday", "startTime": "2:20PM", "endTime": "4:20PM", "subjectName": "DT", "classType": "C"},
  {"day": "Thursday", "startTime": "9:00AM", "endTime": "11:00AM", "subjectName": "DYMOLA", "classType": "C"},
  {"day": "Thursday", "startTime": "11:00AM", "endTime": "12:00PM", "subjectName": "SET", "classType": "TUT_C"},
  {"day": "Thursday", "startTime": "1:20PM", "endTime": "4:20PM", "subjectName": "T&P (3168-CC) / Aptitude", "classType": null},
  {"day": "Friday", "startTime": "9:00AM", "endTime": "12:00PM", "subjectName": "Flutter", "classType": "PR"},
  {"day": "Friday", "startTime": "1:20PM", "endTime": "4:20PM", "subjectName": "T&P (3168-CC) / Softskills", "classType": null},
  {"day": "Saturday", "startTime": "9:00AM", "endTime": "11:00AM", "subjectName": "Flutter", "classType": "TUT"},
  {"day": "Saturday", "startTime": "1:20PM", "endTime": "3:20PM", "subjectName": "SET", "classType": "PR_C"}
]
```

---

## ✅ **Timetable Status**

- ✅ **14 entries** loaded successfully
- ✅ **6 days** covered (Monday-Saturday)
- ✅ **7 subjects** total: UI/UX, Flutter, SET, Mentor, DT, DYMOLA, T&P
- ✅ **Multi-block classes** ready for spanning display
- ✅ **Fixed time slots** implemented (9-10, 10-11, 11:10-12:10, 12:10-1:20, 1:20-2:20, 2:20-3:20, 3:20-4:20)
- ✅ **Lunch period** marked (12:10PM-1:20PM)

**Your timetable is ready to display with proper multi-block spanning! 🎊**
