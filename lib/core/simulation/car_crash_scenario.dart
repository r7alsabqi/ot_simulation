import 'models.dart';

/// Three-step case supplied as text by the project owner. It has no clock, no
/// deteriorating course and no lab targets. For simulation teaching only.
const carCrashScenario = Scenario(
  id: 'car-crash-hemorrhage',
  title: 'High-Speed Car Crash',
  shortTitle: 'Car crash',
  patient: '35-year-old man, 85 kg',
  injuries: 'High-speed car crash: grade IV splenic laceration with hemoperitoneum, unstable pelvic fracture '
      'with expanding retroperitoneal hematoma. No head injury',
  showTargets: false,
  blocks: [
    Block(
      title: 'Before laparotomy',
      send: 'Hb, ABG',
      labsReady: false,
      vitalsOnRequest: true,
      a: Stage(
        readAloud: 'You are the anesthesia resident. The patient has already been induced and intubated. He has '
            'two large-bore IVs and an arterial line. He had 1 unit of blood in the ER for an Hb of 8. '
            'The surgeon is about to open the abdomen. Manage the case.',
        actions: ['Ask for vitals', 'Ask for basic blood tests (Hb)', 'Ask for ABG'],
        moderatorNote: 'If the resident does not ask, give a hint: "Would you like to know the vitals, or any '
            'other parameters?"',
        vitals: Vitals(
          hr: 112, sys: 90, dia: 54, map: 66, spo2: 99, etco2: 32, temp: 35.8,
          note: 'Sinus rhythm, arterial line, FiO₂ 0.6',
        ),
        clinical: 'Intubated, two large-bore IVs, arterial line. Surgeon about to open the abdomen.',
        products: '1 unit of blood in the ER',
        labs: [
          Lab('Hb', 8.6, 'g/dL'), Lab('pH', 7.31), Lab('pCO₂', 40, 'mmHg'), Lab('pO₂', 245, 'mmHg'),
          Lab('HCO₃', 19.5, 'mmol/L'), Lab('BE', -5, 'mmol/L'), Lab('Lactate', 3.9, 'mmol/L'),
          Lab('iCa', 1.08, 'mmol/L'), Lab('K', 4.2, 'mmol/L'), Lab('Na', 138, 'mmol/L'),
          Lab('Glucose', 7.8, 'mmol/L'),
        ],
      ),
    ),
    Block(
      title: 'After laparotomy',
      a: Stage(
        readAloud: 'What will you do next?',
        actions: [
          'Continue MTP 1:1:1: ask the circulating nurse for the next 4 units of each product',
          'Use pressure bags, or a rapid infuser if available',
          'Continue patient warming, provide an extra warmer',
          'Give calcium gluconate',
          'Give another dose of tranexamic acid',
          'Consider cryoprecipitate or fibrinogen concentrate if fibrinogen is below 2 g/L',
          'Assess vitals, blood loss and urine output',
          'Do ABG',
          'Do thromboelastography or ROTEM if available, to tackle the coagulation issue',
        ],
        vitals: Vitals(hr: 120, sys: 82, dia: 48, map: 59, spo2: 98, etco2: 28, temp: 35.5),
        clinical: 'Pale, cool skin. Surgeon packing, field improving.',
        bloodLossMl: 2500,
        products: '4 PRBC, 4 FFP and platelets (1 if single donor, 4 if random donor), in addition to the ER unit',
        urine: '10 mL in the first 10 min',
        labs: [
          Lab('Hb', 7.6, 'g/dL'), Lab('Platelets', 150), Lab('INR', 1.3), Lab('Fibrinogen', 1.6, 'g/L'),
          Lab('pH', 7.29), Lab('BE', -6, 'mmol/L'), Lab('Lactate', 4.6, 'mmol/L'), Lab('iCa', 1.04, 'mmol/L'),
        ],
      ),
    ),
    Block(
      title: 'Transfer to ICU',
      a: Stage(
        readAloud: 'The surgeon has controlled the bleeding. The abdomen is packed and a relook procedure is '
            'planned. The patient is going to ICU intubated and ventilated. Your patient is saved for this '
            'stage. Thank you.',
        actions: [],
        vitals: Vitals(hr: 86, sys: 118, dia: 70, map: 86, spo2: 99, temp: 36.6, note: 'Ventilated, FiO₂ 0.4'),
        clinical: 'Stable. Transfer to ICU.',
        labs: [
          Lab('Hb', 9.7, 'g/dL'), Lab('Platelets', 115), Lab('INR', 1.2), Lab('Fibrinogen', 2.6, 'g/L'),
          Lab('pH', 7.41), Lab('pCO₂', 38, 'mmHg'), Lab('pO₂', 190, 'mmHg'), Lab('HCO₃', 23.5, 'mmol/L'),
          Lab('BE', -1, 'mmol/L'), Lab('Lactate', 1.9, 'mmol/L'), Lab('iCa', 1.21, 'mmol/L'),
          Lab('K', 4.0, 'mmol/L'), Lab('Na', 139, 'mmol/L'), Lab('Glucose', 6.9, 'mmol/L'),
        ],
      ),
    ),
  ],
);
