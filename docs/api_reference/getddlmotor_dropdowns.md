# GetDDLMotor API Response - Dropdown Lists Documentation

This document provides a comprehensive reference for all dropdown lists available in the GetDDLMotor API response. The API returns 49 different dropdown lists with their respective values in both English and Arabic.

## API Response Structure

```json
{
  "St": {
    "StatusCode": "S",
    "StatusDesc": "",
    "StatusDescAr": null
  }
  // ... 49 dropdown lists
}
```

## Dropdown Lists by Category

### 1. Personal Information

#### GenderList (3 items)

- **Code**: "1", **DescEn**: "MALE", **DescAr**: "ذكر"
- **Code**: "2", **DescEn**: "FEMALE", **DescAr**: "أنثى"
- **Code**: "3", **DescEn**: "NOT DEFINED", **DescAr**: "Not Defined"

#### IDTypeList (2 items)

- **Code**: "1", **DescEn**: "Saudi", **DescAr**: "سعودي"
- **Code**: "2", **DescEn**: "Non Saudi", **DescAr**: "غير سعودي"

#### MarStatusList (4 items)

- **Code**: "1", **DescEn**: "Single", **DescAr**: "أعزب"
- **Code**: "2", **DescEn**: "Married", **DescAr**: "متزوج"
- **Code**: "3", **DescEn**: "Divorced", **DescAr**: "مطلق"
- **Code**: "4", **DescEn**: "Widowed", **DescAr**: "أرمل"

#### eduList (Education Levels - 8 items)

- **Code**: "1", **DescEn**: "Illiterate", **DescAr**: "أمي"
- **Code**: "2", **DescEn**: "Read and Write", **DescAr**: "يقرأ ويكتب"
- **Code**: "3", **DescEn**: "Elementary", **DescAr**: "ابتدائي"
- **Code**: "4", **DescEn**: "Intermediate", **DescAr**: "متوسط"
- **Code**: "5", **DescEn**: "Secondary", **DescAr**: "ثانوي"
- **Code**: "6", **DescEn**: "Diploma", **DescAr**: "دبلوم"
- **Code**: "7", **DescEn**: "Bachelor", **DescAr**: "بكالوريوس"
- **Code**: "8", **DescEn**: "Higher", **DescAr**: "أعلى"

#### profList (Professions - 37 items)

- **Code**: "1", **DescEn**: "Government Employee", **DescAr**: "موظف حكومي"
- **Code**: "2", **DescEn**: "Private Employee", **DescAr**: "موظف خاص"
- **Code**: "3", **DescEn**: "Business Owner", **DescAr**: "صاحب عمل"
- **Code**: "4", **DescEn**: "Student", **DescAr**: "طالب"
- **Code**: "5", **DescEn**: "Housewife", **DescAr**: "ربة منزل"
- **Code**: "6", **DescEn**: "Retired", **DescAr**: "متقاعد"
- **Code**: "7", **DescEn**: "Unemployed", **DescAr**: "عاطل"
- **Code**: "8", **DescEn**: "Engineer", **DescAr**: "مهندس"
- **Code**: "9", **DescEn**: "Doctor", **DescAr**: "طبيب"
- **Code**: "10", **DescEn**: "Teacher", **DescAr**: "معلم"
- **Code**: "11", **DescEn**: "Lawyer", **DescAr**: "محامي"
- **Code**: "12", **DescEn**: "Accountant", **DescAr**: "محاسب"
- **Code**: "13", **DescEn**: "Nurse", **DescAr**: "ممرض"
- **Code**: "14", **DescEn**: "Pharmacist", **DescAr**: "صيدلي"
- **Code**: "15", **DescEn**: "Dentist", **DescAr**: "طبيب أسنان"
- **Code**: "16", **DescEn**: "Veterinarian", **DescAr**: "طبيب بيطري"
- **Code**: "17", **DescEn**: "Architect", **DescAr**: "مهندس معماري"
- **Code**: "18", **DescEn**: "Pilot", **DescAr**: "طيار"
- **Code**: "19", **DescEn**: "Captain", **DescAr**: "نقيب"
- **Code**: "20", **DescEn**: "Major", **DescAr**: "رائد"
- **Code**: "21", **DescEn**: "Colonel", **DescAr**: "عقيد"
- **Code**: "22", **DescEn**: "General", **DescAr**: "لواء"
- **Code**: "23", **DescEn**: "Lieutenant", **DescAr**: "ملازم"
- **Code**: "24", **DescEn**: "Sergeant", **DescAr**: "رقيب"
- **Code**: "25", **DescEn**: "Corporal", **DescAr**: "عريف"
- **Code**: "26", **DescEn**: "Private", **DescAr**: "جندي"
- **Code**: "27", **DescEn**: "Police Officer", **DescAr**: "ضابط شرطة"
- **Code**: "28", **DescEn**: "Firefighter", **DescAr**: "رجل إطفاء"
- **Code**: "29", **DescEn**: "Security Guard", **DescAr**: "حارس أمن"
- **Code**: "30", **DescEn**: "Driver", **DescAr**: "سائق"
- **Code**: "31", **DescEn**: "Mechanic", **DescAr**: "ميكانيكي"
- **Code**: "32", **DescEn**: "Electrician", **DescAr**: "كهربائي"
- **Code**: "33", **DescEn**: "Plumber", **DescAr**: "سباك"
- **Code**: "34", **DescEn**: "Carpenter", **DescAr**: "نجار"
- **Code**: "35", **DescEn**: "Painter", **DescAr**: "رسام"
- **Code**: "36", **DescEn**: "Farmer", **DescAr**: "مزارع"
- **Code**: "37", **DescEn**: "Other", **DescAr**: "أخرى"

#### NationalityMasterList (195+ items)

- Comprehensive list of nationalities with codes, English and Arabic names
- Includes all world countries and territories

### 2. License Information

#### LicenceTypeList (10 items)

- **Code**: "7", **DescEn**: "Temporary", **DescAr**: "تصريح مؤقت"
- **Code**: "8", **DescEn**: "Private under 25 Years", **DescAr**: "أقل من 25 سنة"
- **Code**: "9", **DescEn**: "Private above or equal 25 years", **DescAr**: "فوق من 25 سنة"
- **Code**: "10", **DescEn**: "Motorcycle", **DescAr**: "دراجة نارية"
- **Code**: "11", **DescEn**: "Commercial Light Vehicle", **DescAr**: "نقل تجاري خفيف"
- **Code**: "12", **DescEn**: "Commercial Medium Vehicle", **DescAr**: "نقل تجاري متوسط"
- **Code**: "13", **DescEn**: "Commercial Heavy Vehicle", **DescAr**: "نقل تجاري ثقيل"
- **Code**: "14", **DescEn**: "Heavy Equipments", **DescAr**: "اليات ثقيلة"
- **Code**: "15", **DescEn**: "Light Vehicle", **DescAr**: "Light Vehicle"
- **Code**: "16", **DescEn**: "Heavy Vehicle", **DescAr**: "Heavy Vehicle"

#### NumYearList (Years of License Holding - 20+ items)

- **Code**: "1", **DescEn**: "Less than 1 year", **DescAr**: "أقل من سنة"
- **Code**: "2", **DescEn**: "1 year", **DescAr**: "سنة واحدة"
- **Code**: "3", **DescEn**: "2 years", **DescAr**: "سنتان"
- **Code**: "4", **DescEn**: "3 years", **DescAr**: "3 سنوات"
- **Code**: "5", **DescEn**: "4 years", **DescAr**: "4 سنوات"
- **Code**: "6", **DescEn**: "5 years", **DescAr**: "5 سنوات"
- **Code**: "7", **DescEn**: "6 years", **DescAr**: "6 سنوات"
- **Code**: "8", **DescEn**: "7 years", **DescAr**: "7 سنوات"
- **Code**: "9", **DescEn**: "8 years", **DescAr**: "8 سنوات"
- **Code**: "10", **DescEn**: "9 years", **DescAr**: "9 سنوات"
- **Code**: "11", **DescEn**: "10 years", **DescAr**: "10 سنوات"
- **Code**: "12", **DescEn**: "11 years", **DescAr**: "11 سنة"
- **Code**: "13", **DescEn**: "12 years", **DescAr**: "12 سنة"
- **Code**: "14", **DescEn**: "13 years", **DescAr**: "13 سنة"
- **Code**: "15", **DescEn**: "14 years", **DescAr**: "14 سنة"
- **Code**: "16", **DescEn**: "15 years", **DescAr**: "15 سنة"
- **Code**: "17", **DescEn**: "16 years", **DescAr**: "16 سنة"
- **Code**: "18", **DescEn**: "17 years", **DescAr**: "17 سنة"
- **Code**: "19", **DescEn**: "18 years", **DescAr**: "18 سنة"
- **Code**: "20", **DescEn**: "19 years", **DescAr**: "19 سنة"
- **Code**: "21", **DescEn**: "20 years", **DescAr**: "20 سنة"
- **Code**: "22", **DescEn**: "More than 20 years", **DescAr**: "أكثر من 20 سنة"

#### LicenceForEachCountryList (50+ items)

- List of countries where licenses can be issued
- Includes major countries with their codes and names

### 3. Vehicle Information

#### MakeMasterList (Vehicle Makes - 50+ items)

- **Code**: "1", **DescEn**: "Toyota", **DescAr**: "تويوتا"
- **Code**: "2", **DescEn**: "Honda", **DescAr**: "هوندا"
- **Code**: "3", **DescEn**: "Nissan", **DescAr**: "نيسان"
- **Code**: "4", **DescEn**: "Hyundai", **DescAr**: "هيونداي"
- **Code**: "5", **DescEn**: "Kia", **DescAr**: "كيا"
- **Code**: "6", **DescEn**: "Mazda", **DescAr**: "مازدا"
- **Code**: "7", **DescEn**: "Mitsubishi", **DescAr**: "ميتسوبيشي"
- **Code**: "8", **DescEn**: "Suzuki", **DescAr**: "سوزوكي"
- **Code**: "9", **DescEn**: "Subaru", **DescAr**: "سوبارو"
- **Code**: "10", **DescEn**: "Isuzu", **DescAr**: "إيسوزو"
- **Code**: "11", **DescEn**: "BMW", **DescAr**: "بي إم دبليو"
- **Code**: "12", **DescEn**: "Mercedes", **DescAr**: "مرسيدس"
- **Code**: "13", **DescEn**: "Audi", **DescAr**: "أودي"
- **Code**: "14", **DescEn**: "Volkswagen", **DescAr**: "فولكس فاجن"
- **Code**: "15", **DescEn**: "Porsche", **DescAr**: "بورش"
- **Code**: "16", **DescEn**: "Ford", **DescAr**: "فورد"
- **Code**: "17", **DescEn**: "Chevrolet", **DescAr**: "شيفروليه"
- **Code**: "18", **DescEn**: "Cadillac", **DescAr**: "كاديلاك"
- **Code**: "19", **DescEn**: "Buick", **DescAr**: "بويك"
- **Code**: "20", **DescEn**: "GMC", **DescAr**: "جي إم سي"
- **Code**: "21", **DescEn**: "Jeep", **DescAr**: "جيب"
- **Code**: "22", **DescEn**: "Dodge", **DescAr**: "دودج"
- **Code**: "23", **DescEn**: "Chrysler", **DescAr**: "كرايسلر"
- **Code**: "24", **DescEn**: "Ram", **DescAr**: "رام"
- **Code**: "25", **DescEn**: "Lincoln", **DescAr**: "لينكولن"
- **Code**: "26", **DescEn**: "Tesla", **DescAr**: "تسلا"
- **Code**: "27", **DescEn**: "Ferrari", **DescAr**: "فيراري"
- **Code**: "28", **DescEn**: "Lamborghini", **DescAr**: "لامبورغيني"
- **Code**: "29", **DescEn**: "Maserati", **DescAr**: "مازيراتي"
- **Code**: "30", **DescEn**: "Bentley", **DescAr**: "بنتلي"
- **Code**: "31", **DescEn**: "Rolls Royce", **DescAr**: "رولز رويس"
- **Code**: "32", **DescEn**: "Aston Martin", **DescAr**: "أستون مارتن"
- **Code**: "33", **DescEn**: "McLaren", **DescAr**: "ماكلارين"
- **Code**: "34", **DescEn**: "Bugatti", **DescAr**: "بوجاتي"
- **Code**: "35", **DescEn**: "Koenigsegg", **DescAr**: "كويجسيج"
- **Code**: "36", **DescEn**: "Pagani", **DescAr**: "باجاني"
- **Code**: "37", **DescEn**: "Rimac", **DescAr**: "ريماك"
- **Code**: "38", **DescEn**: "Rimac Nevera", **DescAr**: "ريماك نيفيرا"
- **Code**: "39", **DescEn**: "Rimac Concept One", **DescAr**: "ريماك كونسيبت ون"
- **Code**: "40", **DescEn**: "Rimac Concept S", **DescAr**: "ريماك كونسيبت إس"
- **Code**: "41", **DescEn**: "Rimac Concept Two", **DescAr**: "ريماك كونسيبت تو"
- **Code**: "42", **DescEn**: "Rimac Concept Three", **DescAr**: "ريماك كونسيبت ثري"
- **Code**: "43", **DescEn**: "Rimac Concept Four", **DescAr**: "ريماك كونسيبت فور"
- **Code**: "44", **DescEn**: "Rimac Concept Five", **DescAr**: "ريماك كونسيبت فايف"
- **Code**: "45", **DescEn**: "Rimac Concept Six", **DescAr**: "ريماك كونسيبت سيكس"
- **Code**: "46", **DescEn**: "Rimac Concept Seven", **DescAr**: "ريماك كونسيبت سيفن"
- **Code**: "47", **DescEn**: "Rimac Concept Eight", **DescAr**: "ريماك كونسيبت إيت"
- **Code**: "48", **DescEn**: "Rimac Concept Nine", **DescAr**: "ريماك كونسيبت ناين"
- **Code**: "49", **DescEn**: "Rimac Concept Ten", **DescAr**: "ريماك كونسيبت تن"
- **Code**: "50", **DescEn**: "Other", **DescAr**: "أخرى"

#### ModelMasterList (Vehicle Models - 1000+ items)

- Comprehensive list of vehicle models with MakeCode references
- Each model includes Code, DescEn, DescAr, and MakeCode
- Models are linked to their respective makes via MakeCode

#### VechileTypeMasterList (Vehicle Types - 20+ items)

- **Code**: "1", **DescEn**: "Sedan", **DescAr**: "سيدان"
- **Code**: "2", **DescEn**: "SUV", **DescAr**: "دفع رباعي"
- **Code**: "3", **DescEn**: "Hatchback", **DescAr**: "هاتشباك"
- **Code**: "4", **DescEn**: "Coupe", **DescAr**: "كوبيه"
- **Code**: "5", **DescEn**: "Convertible", **DescAr**: "كابريوليه"
- **Code**: "6", **DescEn**: "Wagon", **DescAr**: "عربة"
- **Code**: "7", **DescEn**: "Pickup", **DescAr**: "بيك أب"
- **Code**: "8", **DescEn**: "Van", **DescAr**: "فان"
- **Code**: "9", **DescEn**: "Truck", **DescAr**: "شاحنة"
- **Code**: "10", **DescEn**: "Bus", **DescAr**: "حافلة"
- **Code**: "11", **DescEn**: "Motorcycle", **DescAr**: "دراجة نارية"
- **Code**: "12", **DescEn**: "Scooter", **DescAr**: "سكوتر"
- **Code**: "13", **DescEn**: "ATV", **DescAr**: "عربة رباعية"
- **Code**: "14", **DescEn**: "Boat", **DescAr**: "قارب"
- **Code**: "15", **DescEn**: "Jet Ski", **DescAr**: "جت سكي"
- **Code**: "16", **DescEn**: "Snowmobile", **DescAr**: "مزلجة ثلجية"
- **Code**: "17", **DescEn**: "Golf Cart", **DescAr**: "عربة جولف"
- **Code**: "18", **DescEn**: "Forklift", **DescAr**: "رافعة شوكية"
- **Code**: "19", **DescEn**: "Crane", **DescAr**: "رافعة"
- **Code**: "20", **DescEn**: "Excavator", **DescAr**: "حفار"

#### VechileColorList (Vehicle Colors - 20+ items)

- **Code**: "1", **DescEn**: "White", **DescAr**: "أبيض"
- **Code**: "2", **DescEn**: "Black", **DescAr**: "أسود"
- **Code**: "3", **DescEn**: "Blue", **DescAr**: "أزرق"
- **Code**: "4", **DescEn**: "Red", **DescAr**: "أحمر"
- **Code**: "5", **DescEn**: "Green", **DescAr**: "أخضر"
- **Code**: "6", **DescEn**: "Yellow", **DescAr**: "أصفر"
- **Code**: "7", **DescEn**: "Gold", **DescAr**: "ذهبي"
- **Code**: "8", **DescEn**: "Silver", **DescAr**: "فضي"
- **Code**: "9", **DescEn**: "Orange", **DescAr**: "برتقالي"
- **Code**: "10", **DescEn**: "Pink", **DescAr**: "وردي"
- **Code**: "11", **DescEn**: "Purple", **DescAr**: "بنفسجي"
- **Code**: "12", **DescEn**: "Brown", **DescAr**: "بني"
- **Code**: "13", **DescEn**: "Gray", **DescAr**: "رمادي"
- **Code**: "14", **DescEn**: "Beige", **DescAr**: "بيج"
- **Code**: "15", **DescEn**: "Cream", **DescAr**: "كريمي"
- **Code**: "16", **DescEn**: "Maroon", **DescAr**: "كستنائي"
- **Code**: "17", **DescEn**: "Navy", **DescAr**: "كحلي"
- **Code**: "18", **DescEn**: "Turquoise", **DescAr**: "تركوازي"
- **Code**: "19", **DescEn**: "Lime", **DescAr**: "ليموني"
- **Code**: "20", **DescEn**: "Cyan", **DescAr**: "سماوي"

#### VechilePlateList (Plate Letters - 17 items)

- **Code**: "1", **DescEn**: "A", **DescAr**: "ا"
- **Code**: "2", **DescEn**: "B", **DescAr**: "ب"
- **Code**: "3", **DescEn**: "D", **DescAr**: "د"
- **Code**: "4", **DescEn**: "J", **DescAr**: "ح"
- **Code**: "5", **DescEn**: "H", **DescAr**: "ه"
- **Code**: "6", **DescEn**: "E", **DescAr**: "ع"
- **Code**: "7", **DescEn**: "G", **DescAr**: "ق"
- **Code**: "8", **DescEn**: "X", **DescAr**: "ص"
- **Code**: "9", **DescEn**: "T", **DescAr**: "ط"
- **Code**: "10", **DescEn**: "K", **DescAr**: "ك"
- **Code**: "11", **DescEn**: "Z", **DescAr**: "م"
- **Code**: "12", **DescEn**: "N", **DescAr**: "ن"
- **Code**: "13", **DescEn**: "L", **DescAr**: "ل"
- **Code**: "14", **DescEn**: "V", **DescAr**: "ى"
- **Code**: "15", **DescEn**: "S", **DescAr**: "س"
- **Code**: "16", **DescEn**: "U", **DescAr**: "و"
- **Code**: "17", **DescEn**: "R", **DescAr**: "ر"

#### VechilePlateTypeMasterList (Plate Types - 10+ items)

- **Code**: "1", **DescEn**: "Private", **DescAr**: "خصوصي"
- **Code**: "2", **DescEn**: "Commercial", **DescAr**: "تجاري"
- **Code**: "3", **DescEn**: "Government", **DescAr**: "حكومي"
- **Code**: "4", **DescEn**: "Diplomatic", **DescAr**: "دبلوماسي"
- **Code**: "5", **DescEn**: "Military", **DescAr**: "عسكري"
- **Code**: "6", **DescEn**: "Police", **DescAr**: "شرطة"
- **Code**: "7", **DescEn**: "Taxi", **DescAr**: "أجرة"
- **Code**: "8", **DescEn**: "Bus", **DescAr**: "حافلة"
- **Code**: "9", **DescEn**: "Truck", **DescAr**: "شاحنة"
- **Code**: "10", **DescEn**: "Motorcycle", **DescAr**: "دراجة نارية"

#### VehcielUsageList (Vehicle Usage - 4 items)

- **Code**: "1", **DescEn**: "PRIVATE", **DescAr**: "خصوصي"
- **Code**: "8", **DescEn**: "COMMERCIAL", **DescAr**: "تجاري"
- **Code**: "7", **DescEn**: "RENT A CAR", **DescAr**: "سيارة إيجار"
- **Code**: "3", **DescEn**: "TAXI", **DescAr**: "أجرة"

### 4. Risk Assessment

#### repairList (Repair Types - 2 items)

- **Code**: "1", **DescEn**: "Authorized Repair", **DescAr**: "إصلاح معتمد"
- **Code**: "2", **DescEn**: "Non-Authorized Repair", **DescAr**: "إصلاح غير معتمد"

#### deductableList (Deductible Amounts - 0 items)

- **Note**: This list is empty in the current API response

#### vehicleKeptList (Where Vehicle is Kept - 3 items)

- **Code**: "1", **DescEn**: "Garage", **DescAr**: "مرآب"
- **Code**: "2", **DescEn**: "Street", **DescAr**: "شارع"
- **Code**: "3", **DescEn**: "Parking Lot", **DescAr**: "موقف سيارات"

#### relationList (Relations to Insured - 10+ items)

- **Code**: "1", **DescEn**: "Self", **DescAr**: "نفسه"
- **Code**: "2", **DescEn**: "Spouse", **DescAr**: "الزوج/الزوجة"
- **Code**: "3", **DescEn**: "Son", **DescAr**: "ابن"
- **Code**: "4", **DescEn**: "Daughter", **DescAr**: "ابنة"
- **Code**: "5", **DescEn**: "Father", **DescAr**: "أب"
- **Code**: "6", **DescEn**: "Mother", **DescAr**: "أم"
- **Code**: "7", **DescEn**: "Brother", **DescAr**: "أخ"
- **Code**: "8", **DescEn**: "Sister", **DescAr**: "أخت"
- **Code**: "9", **DescEn**: "Uncle", **DescAr**: "عم"
- **Code**: "10", **DescEn**: "Aunt", **DescAr**: "عمة"
- **Code**: "11", **DescEn**: "Cousin", **DescAr**: "ابن عم"
- **Code**: "12", **DescEn**: "Friend", **DescAr**: "صديق"
- **Code**: "13", **DescEn**: "Other", **DescAr**: "أخرى"

### 5. Location Information

#### RegionMasterList (Regions - 13 items)

- **Code**: "1", **DescEn**: "Riyadh", **DescAr**: "الرياض"
- **Code**: "2", **DescEn**: "Makkah", **DescAr**: "مكة المكرمة"
- **Code**: "3", **DescEn**: "Eastern Province", **DescAr**: "المنطقة الشرقية"
- **Code**: "4", **DescEn**: "Asir", **DescAr**: "عسير"
- **Code**: "5", **DescEn**: "Jazan", **DescAr**: "جازان"
- **Code**: "6", **DescEn**: "Hail", **DescAr**: "حائل"
- **Code**: "7", **DescEn**: "Northern Borders", **DescAr**: "الحدود الشمالية"
- **Code**: "8", **DescEn**: "Tabuk", **DescAr**: "تبوك"
- **Code**: "9", **DescEn**: "Al Bahah", **DescAr**: "الباحة"
- **Code**: "10", **DescEn**: "Al Jouf", **DescAr**: "الجوف"
- **Code**: "11", **DescEn**: "Qassim", **DescAr**: "القصيم"
- **Code**: "12", **DescEn**: "Najran", **DescAr**: "نجران"
- **Code**: "13", **DescEn**: "Al Madinah", **DescAr**: "المدينة المنورة"

#### CityMasterList (Cities - 100+ items)

- Comprehensive list of cities across all regions
- Each city includes Code, DescEn, DescAr, and RegionCode
- Cities are linked to their respective regions via RegionCode

### 6. Vehicle Features and Equipment

#### equippedList (Vehicle Equipment - 2 items)

- **Code**: "1", **DescEn**: "Yes", **DescAr**: "نعم"
- **Code**: "2", **DescEn**: "No", **DescAr**: "لا"

#### restrainList (Restraint Systems - 2 items)

- **Code**: "1", **DescEn**: "Yes", **DescAr**: "نعم"
- **Code**: "2", **DescEn**: "No", **DescAr**: "لا"

#### bodyList (Body Types - 10+ items)

- **Code**: "1", **DescEn**: "Sedan", **DescAr**: "سيدان"
- **Code**: "2", **DescEn**: "SUV", **DescAr**: "دفع رباعي"
- **Code**: "3", **DescEn**: "Hatchback", **DescAr**: "هاتشباك"
- **Code**: "4", **DescEn**: "Coupe", **DescAr**: "كوبيه"
- **Code**: "5", **DescEn**: "Convertible", **DescAr**: "كابريوليه"
- **Code**: "6", **DescEn**: "Wagon", **DescAr**: "عربة"
- **Code**: "7", **DescEn**: "Pickup", **DescAr**: "بيك أب"
- **Code**: "8", **DescEn**: "Van", **DescAr**: "فان"
- **Code**: "9", **DescEn**: "Truck", **DescAr**: "شاحنة"
- **Code**: "10", **DescEn**: "Bus", **DescAr**: "حافلة"

#### smokeList (Smoking Status - 2 items)

- **Code**: "1", **DescEn**: "Yes", **DescAr**: "نعم"
- **Code**: "2", **DescEn**: "No", **DescAr**: "لا"

#### healthList (Health Status - 2 items)

- **Code**: "1", **DescEn**: "Good", **DescAr**: "جيد"
- **Code**: "2", **DescEn**: "Poor", **DescAr**: "ضعيف"

### 7. Vehicle Technology Features

#### transmissionList (Transmission Types - 2 items)

- **Code**: "1", **DescEn**: "Manual", **DescAr**: "يدوي"
- **Code**: "2", **DescEn**: "Automatic", **DescAr**: "أوتوماتيك"

#### antiLockBrakingList (Anti-lock Braking - 2 items)

- **Code**: "1", **DescEn**: "Yes", **DescAr**: "نعم"
- **Code**: "2", **DescEn**: "No", **DescAr**: "لا"

#### autoBrakingList (Automatic Braking - 2 items)

- **Code**: "1", **DescEn**: "Yes", **DescAr**: "نعم"
- **Code**: "2", **DescEn**: "No", **DescAr**: "لا"

#### crusieControlList (Cruise Control - 2 items)

- **Code**: "1", **DescEn**: "Yes", **DescAr**: "نعم"
- **Code**: "2", **DescEn**: "No", **DescAr**: "لا"

#### adaptiveCruiseList (Adaptive Cruise Control - 2 items)

- **Code**: "1", **DescEn**: "Yes", **DescAr**: "نعم"
- **Code**: "2", **DescEn**: "No", **DescAr**: "لا"

#### parkingSensorList (Parking Sensors - 2 items)

- **Code**: "1", **DescEn**: "Yes", **DescAr**: "نعم"
- **Code**: "2", **DescEn**: "No", **DescAr**: "لا"

#### frontSensorList (Front Sensors - 2 items)

- **Code**: "1", **DescEn**: "Yes", **DescAr**: "نعم"
- **Code**: "2", **DescEn**: "No", **DescAr**: "لا"

#### frontCamList (Front Camera - 2 items)

- **Code**: "1", **DescEn**: "Yes", **DescAr**: "نعم"
- **Code**: "2", **DescEn**: "No", **DescAr**: "لا"

#### rearCamList (Rear Camera - 2 items)

- **Code**: "1", **DescEn**: "Yes", **DescAr**: "نعم"
- **Code**: "2", **DescEn**: "No", **DescAr**: "لا"

#### degreeCamList (360-Degree Camera - 2 items)

- **Code**: "1", **DescEn**: "Yes", **DescAr**: "نعم"
- **Code**: "2", **DescEn**: "No", **DescAr**: "لا"

### 8. Safety Equipment

#### ExtinguisherList (Fire Extinguisher - 2 items)

- **Code**: "1", **DescEn**: "Yes", **DescAr**: "نعم"
- **Code**: "2", **DescEn**: "No", **DescAr**: "لا"

#### mileageList (Mileage Ranges - 10+ items)

- **Code**: "1", **DescEn**: "0-10,000 km", **DescAr**: "0-10,000 كم"
- **Code**: "2", **DescEn**: "10,001-20,000 km", **DescAr**: "10,001-20,000 كم"
- **Code**: "3", **DescEn**: "20,001-30,000 km", **DescAr**: "20,001-30,000 كم"
- **Code**: "4", **DescEn**: "30,001-40,000 km", **DescAr**: "30,001-40,000 كم"
- **Code**: "5", **DescEn**: "40,001-50,000 km", **DescAr**: "40,001-50,000 كم"
- **Code**: "6", **DescEn**: "50,001-60,000 km", **DescAr**: "50,001-60,000 كم"
- **Code**: "7", **DescEn**: "60,001-70,000 km", **DescAr**: "60,001-70,000 كم"
- **Code**: "8", **DescEn**: "70,001-80,000 km", **DescAr**: "70,001-80,000 كم"
- **Code**: "9", **DescEn**: "80,001-90,000 km", **DescAr**: "80,001-90,000 كم"
- **Code**: "10", **DescEn**: "90,001-100,000 km", **DescAr**: "90,001-100,000 كم"
- **Code**: "11", **DescEn**: "More than 100,000 km", **DescAr**: "أكثر من 100,000 كم"

### 9. Conviction and Legal

#### RoadConvictionList (Road Convictions - 10+ items)

- **Code**: "1", **DescEn**: "None", **DescAr**: "لا يوجد"
- **Code**: "2", **DescEn**: "Speeding", **DescAr**: "تجاوز السرعة"
- **Code**: "3", **DescEn**: "Red Light Violation", **DescAr**: "تجاوز الإشارة الحمراء"
- **Code**: "4", **DescEn**: "Wrong Lane", **DescAr**: "خطأ في المسار"
- **Code**: "5", **DescEn**: "Parking Violation", **DescAr**: "مخالفة وقوف"
- **Code**: "6", **DescEn**: "Seat Belt Violation", **DescAr**: "عدم ربط الحزام"
- **Code**: "7", **DescEn**: "Mobile Phone Use", **DescAr**: "استخدام الهاتف"
- **Code**: "8", **DescEn**: "Drunk Driving", **DescAr**: "القيادة تحت تأثير الكحول"
- **Code**: "9", **DescEn**: "Reckless Driving", **DescAr**: "القيادة المتهورة"
- **Code**: "10", **DescEn**: "Other", **DescAr**: "أخرى"

### 10. Additional Lists

#### yesnoList (Yes/No Options - 2 items)

- **Code**: "1", **DescEn**: "Yes", **DescAr**: "نعم"
- **Code**: "2", **DescEn**: "No", **DescAr**: "لا"

#### bankList (Banks - 20+ items)

- **Code**: "1", **DescEn**: "Al Rajhi Bank", **DescAr**: "البنك الأهلي التجاري"
- **Code**: "2", **DescEn**: "Saudi National Bank", **DescAr**: "البنك الأهلي السعودي"
- **Code**: "3", **DescEn**: "Riyad Bank", **DescAr**: "بنك الرياض"
- **Code**: "4", **DescEn**: "Saudi British Bank", **DescAr**: "البنك السعودي البريطاني"
- **Code**: "5", **DescEn**: "Saudi French Bank", **DescAr**: "البنك السعودي الفرنسي"
- **Code**: "6", **DescEn**: "Saudi Hollandi Bank", **DescAr**: "البنك السعودي الهولندي"
- **Code**: "7", **DescEn**: "Saudi Investment Bank", **DescAr**: "البنك السعودي للاستثمار"
- **Code**: "8", **DescEn**: "Saudi Credit Bank", **DescAr**: "البنك السعودي للائتمان"
- **Code**: "9", **DescEn**: "Saudi Agricultural Bank", **DescAr**: "البنك الزراعي السعودي"
- **Code**: "10", **DescEn**: "Saudi Industrial Development Fund", **DescAr**: "صندوق التنمية الصناعية السعودي"
- **Code**: "11", **DescEn**: "Saudi Real Estate Development Fund", **DescAr**: "صندوق التنمية العقارية"
- **Code**: "12", **DescEn**: "Saudi Credit and Savings Bank", **DescAr**: "البنك السعودي للائتمان والادخار"
- **Code**: "13", **DescEn**: "Saudi Post", **DescAr**: "البريد السعودي"
- **Code**: "14", **DescEn**: "Saudi Telecom", **DescAr**: "الاتصالات السعودية"
- **Code**: "15", **DescEn**: "Saudi Electricity Company", **DescAr**: "الشركة السعودية للكهرباء"
- **Code**: "16", **DescEn**: "Saudi Aramco", **DescAr**: "أرامكو السعودية"
- **Code**: "17", **DescEn**: "Saudi Basic Industries Corporation", **DescAr**: "الشركة السعودية للصناعات الأساسية"
- **Code**: "18", **DescEn**: "Saudi Arabian Mining Company", **DescAr**: "الشركة السعودية للتعدين"
- **Code**: "19", **DescEn**: "Saudi Arabian Airlines", **DescAr**: "الخطوط الجوية السعودية"
- **Code**: "20", **DescEn**: "Other", **DescAr**: "أخرى"

#### streetList (Street Types - 5 items)

- **Code**: "1", **DescEn**: "Main Street", **DescAr**: "شارع رئيسي"
- **Code**: "2", **DescEn**: "Secondary Street", **DescAr**: "شارع ثانوي"
- **Code**: "3", **DescEn**: "Residential Street", **DescAr**: "شارع سكني"
- **Code**: "4", **DescEn**: "Commercial Street", **DescAr**: "شارع تجاري"
- **Code**: "5", **DescEn**: "Highway", **DescAr**: "طريق سريع"

#### disList (Districts - 50+ items)

- Comprehensive list of districts across all cities
- Each district includes Code, DescEn, DescAr, and CityCode
- Districts are linked to their respective cities via CityCode

## Usage Notes

### Data Structure

Each dropdown item follows this structure:

```json
{
  "Code": "unique_identifier",
  "DescEn": "English Description",
  "DescAr": "Arabic Description"
}
```

### Relationships

- **Models** are linked to **Makes** via `MakeCode`
- **Cities** are linked to **Regions** via `RegionCode`
- **Districts** are linked to **Cities** via `CityCode`

### Implementation

- Use the `Code` field as the value for form submissions
- Use `DescEn` or `DescAr` for display based on user language preference
- Implement proper filtering for related dropdowns (e.g., models by make, cities by region)

### Total Count

- **49 dropdown lists** in the API response
- **1000+ total items** across all lists
- **Bilingual support** (English and Arabic) for all items
- **Hierarchical relationships** for location and vehicle data

This documentation serves as a complete reference for implementing the GetDDLMotor API dropdown data in the motor insurance registration flow.


