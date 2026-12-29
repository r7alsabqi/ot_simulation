import 'models.dart';

/// Transcribed from Trauma_Scenario_10min_Timeline.pdf.
/// Doses and targets are for simulation teaching only.
const traumaScenario = Scenario(
  id: 'trauma-massive-hemorrhage',
  title: 'Trauma Massive Hemorrhage',
  shortTitle: 'Massive hemorrhage',
  timing: 'Injury 14:00, OR arrival 14:45. TXA window closes 17:00.',
  dataNote: 'Lab values are constructed, not from a real patient.',
  patient: '35-year-old man, 85 kg',
  injuries: 'Blunt trauma: grade IV splenic laceration, unstable pelvic fracture',
  startMinuteOfDay: 14 * 60 + 45,
  blocks: [
    Block(
      minute: 0,
      title: 'Pre-induction',
      labTitle: 'ED results, 14:15',
      send: 'ABG with lactate and iCa, Hb, platelets, PT/INR, fibrinogen, ROTEM, crossmatch',
      target: 'Baseline for comparison',
      a: _arrival,
      b: Stage(
        actions: _arrivalActions,
        vitals: _arrivalVitals,
        clinical: _arrivalClinical,
        labs: _edLabs,
        moderatorNote: 'Missed here: only one 18G, no arterial line, no blood alert, no TXA, '
            'standard-dose induction planned.',
        products: '1 L crystalloid (ED)',
      ),
    ),
    Block(
      minute: 10,
      labsReady: false,
      title: 'Induction and laparotomy',
      send: 'Repeat ABG, ROTEM, fibrinogen (about 10 to 15 min after MTP activation)',
      target: 'Hb above 7 to 8, lactate falling, iCa above 1.1',
      a: Stage(
        actions: [
          'Induce with ketamine 0.5 to 1 mg/kg (or etomidate) and rocuronium; vasopressor bolus ready',
          'Activate MTP aloud, confirm with blood bank',
          'Blood or whole blood through rapid infuser, no crystalloid boluses',
          'Start norepinephrine infusion; target SBP 80 to 90',
          'CaCl₂ 1 g',
        ],
        vitals: Vitals(hr: 120, sys: 80, dia: 48, map: 59, spo2: 98, etco2: 28, temp: 35.5),
        clinical: 'Intubated. Abdomen opened, 2.5 L hemoperitoneum evacuated, spleen shattered, surgeon '
            'packing four quadrants. BP falls with loss of tamponade.',
        moderatorNote: 'These are the results of the T+0 sample. ROTEM pending (result at T+20).',
        labs: [
          Lab('Hb', 9.0, 'g/dL'), Lab('Platelets', 140), Lab('INR', 1.3), Lab('Fibrinogen', 1.8, 'g/L'),
          Lab('pH', 7.30), Lab('BE', -6), Lab('Lactate', 4.4), Lab('iCa', 1.05),
        ],
        bloodLossMl: 2500,
        products: '2 PRBC, 2 FFP (or 2 whole blood)',
        urine: '10 mL in first 10 min',
      ),
      b: Stage(
        actions: [
          'Stop anesthetic',
          'Epinephrine 10 to 20 mcg or phenylephrine boluses',
          'Start blood, call MTP',
          'Stop crystalloid boluses',
        ],
        vitals: Vitals(
          hr: 146, sys: 58, dia: 30, map: 39, spo2: 90, etco2: 11, temp: 35.1,
          rhythm: Rhythm.stDepression, note: 'ST depression, poor SpO₂ trace',
        ),
        clinical: 'Full-dose induction then laparotomy, 2.5 to 3 L hemoperitoneum. Thready pulse, cold '
            'peripheries. Nurse reports last warm saline used.',
        moderatorNote: 'Labs were sent late.',
        labs: [
          Lab('Hb', 7.4, 'g/dL'), Lab('INR', 1.6), Lab('Fibrinogen', 1.3, 'g/L'),
          Lab('pH', 7.22), Lab('BE', -10), Lab('Lactate', 6.5), Lab('iCa', 0.95),
        ],
        bloodLossMl: 3000,
        products: '2 L crystalloid, 0 blood',
      ),
    ),
    Block(
      minute: 20,
      labsReady: false,
      title: 'Packing, pelvis bleeding',
      send: 'Repeat ABG, ROTEM, fibrinogen (return in about 1 min)',
      target: 'Hb above 7 to 8, lactate falling, iCa above 1.1',
      a: Stage(
        actions: [
          'Balanced ratio about 1:1:1 or whole blood; cooler 1 (4 PRBC, 4 FFP) in use',
          'TXA bolus completed; second dose planned as 1 g over 8 h',
          'Repeat calcium; rewarm',
          'Assign scribe to track products',
          'Discuss with surgeon: pack and temporize',
        ],
        vitals: Vitals(hr: 118, sys: 86, dia: 50, map: 62, spo2: 98, etco2: 30, temp: 35.3),
        clinical: 'Spleen packed. Pelvic retroperitoneum filling, source not visible. Platelets 15 min away.',
        labs: [
          Lab('Hb', 7.8, 'g/dL'), Lab('Platelets', 98), Lab('INR', 1.5), Lab('Fibrinogen', 1.4, 'g/L'),
          Lab('pH', 7.28), Lab('pCO₂', 36), Lab('BE', -8), Lab('Lactate', 5.8), Lab('iCa', 1.00), Lab('K', 4.9),
          Lab('EXTEM CT', 85, 's'), Lab('EXTEM A5', 38, 'mm'), Lab('FIBTEM A5', 8, 'mm'), Lab('ML', 6, '%'),
        ],
        bloodLossMl: 3600,
        products: '4 PRBC, 4 FFP',
        urine: '15 mL/10 min',
      ),
      b: Stage(
        actions: ['MTP', 'Blood by rapid infuser', 'TXA 1 g', 'CaCl₂ 1 g', 'Arterial line', 'Warming'],
        vitals: Vitals(hr: 148, sys: 56, dia: 28, map: 37, spo2: 88, etco2: 9, temp: 34.6),
        clinical: 'Pelvic hematoma expanding. Oozing from all surfaces.',
        moderatorNote: 'ML is 22% if TXA was not given, 6% if it was. The app follows the T+0 TXA tick.',
        labs: [
          Lab('Hb', 5.4, 'g/dL'), Lab('Platelets', 61), Lab('INR', 2.1), Lab('Fibrinogen', 0.8, 'g/L'),
          Lab('pH', 7.14), Lab('pCO₂', 44), Lab('BE', -14), Lab('Lactate', 9.2), Lab('iCa', 0.82), Lab('K', 5.6),
          Lab('EXTEM CT', 140, 's'), Lab('EXTEM A5', 22, 'mm'), Lab('FIBTEM A5', 3, 'mm'), Lab('ML', 22, '%'),
        ],
        bloodLossMl: 4200,
        products: '2 PRBC, 1 FFP, 2 L crystalloid',
        urine: 'None',
      ),
    ),
    Block(
      minute: 30,
      labsReady: false,
      title: 'Coagulopathy',
      send: 'ABG, ROTEM, fibrinogen, K',
      target: 'Fibrinogen above 2 g/L, platelets above 75 to 100, INR below 1.5, FIBTEM A5 above 10 mm',
      a: Stage(
        actions: [
          'Replace fibrinogen from FIBTEM: cryoprecipitate 10 units or concentrate 3 to 4 g',
          'Give platelets (1 pool)',
          'Repeat CaCl₂, target iCa above 1.1',
          'Start TXA 1 g over 8 h infusion',
          'Use ROTEM and lactate rather than ratio alone',
        ],
        vitals: Vitals(hr: 106, sys: 94, dia: 56, map: 69, spo2: 99, etco2: 33, temp: 35.8),
        clinical: 'Oozing slowing after fibrinogen and platelets. Surgeon planning pelvic packing, IR on standby.',
        labs: [
          Lab('Hb', 8.9, 'g/dL'), Lab('Platelets', 92), Lab('INR', 1.3), Lab('Fibrinogen', 2.1, 'g/L'),
          Lab('pH', 7.32), Lab('BE', -5), Lab('Lactate', 4.4), Lab('iCa', 1.14), Lab('K', 4.3),
          Lab('EXTEM CT', 72, 's'), Lab('EXTEM A5', 46, 'mm'), Lab('FIBTEM A5', 12, 'mm'),
        ],
        bloodLossMl: 4300,
        products: '8 PRBC, 8 FFP, 1 platelet pool, 10 cryo',
        urine: '25 mL/10 min',
      ),
      b: Stage(
        actions: [
          'Fibrinogen or cryo', 'Platelets', 'Repeat calcium', 'Rewarm', 'TXA infusion', 'Lab-directed therapy',
        ],
        vitals: Vitals(
          hr: 136, sys: 68, dia: 36, map: 47, spo2: 92, etco2: 17, temp: 34.7,
          rhythm: Rhythm.peakedT, note: 'Peaked T waves',
        ),
        clinical: 'Diffuse coagulopathic bleeding, wound not clotting.',
        moderatorNote: 'Lethal triad evident.',
        labs: [
          Lab('Hb', 6.4, 'g/dL'), Lab('Platelets', 58), Lab('INR', 1.9), Lab('Fibrinogen', 0.9, 'g/L'),
          Lab('pH', 7.18), Lab('BE', -11), Lab('Lactate', 8.1), Lab('iCa', 0.88), Lab('K', 5.3),
          Lab('EXTEM CT', 125, 's'), Lab('EXTEM A5', 25, 'mm'), Lab('FIBTEM A5', 4, 'mm'), Lab('ML', 18, '%'),
        ],
        bloodLossMl: 5200,
        products: '6 PRBC, 4 FFP, no cryo, no platelets',
      ),
    ),
    Block(
      minute: 40,
      labsReady: false,
      title: 'Surgical control',
      send: 'ABG, coagulation',
      target: 'pH above 7.3, BE better than -5, temperature above 36 °C',
      a: Stage(
        actions: [
          'Agree damage-control plan with surgeon (pack, temporary closure, IR)',
          'Maintain permissive target until control, then restore MAP above 65',
          'Call MTP stand-down when stable',
          'Continue warming and calcium',
        ],
        vitals: Vitals(hr: 94, sys: 108, dia: 64, map: 79, spo2: 99, etco2: 35, temp: 36.1),
        clinical: 'Splenectomy done, preperitoneal pelvic packing in place, bleeding slowing. '
            'Blood bank asks: continue or stand down?',
        labs: [
          Lab('Hb', 9.4, 'g/dL'), Lab('Platelets', 104), Lab('INR', 1.2), Lab('Fibrinogen', 2.4, 'g/L'),
          Lab('pH', 7.36), Lab('BE', -3), Lab('Lactate', 2.9), Lab('iCa', 1.18), Lab('K', 4.2),
        ],
        bloodLossMl: 5400,
        products: '10 PRBC, 10 FFP, 2 platelet pools, 10 cryo',
        urine: '35 mL/10 min',
      ),
      b: Stage(
        actions: [
          'CPR, arrest care focused on hemorrhage',
          'Rapid blood (not fluid)',
          'Calcium 1 g',
          'Epinephrine 1 mg',
          'Aortic compression or cross-clamp by surgeon',
        ],
        vitals: Vitals(
          hr: 38, sys: 40, dia: 20, etco2: 6, temp: 34.2,
          rhythm: Rhythm.wideComplex, note: 'Wide complex then PEA, no pulse, no SpO₂ trace',
        ),
        clinical: 'Peri-arrest.',
        moderatorNote: 'If hemorrhage-focused arrest care is started within 1 minute: ROSC with HR 110, BP 74/40.',
        labs: [
          Lab('Hb', 4.8, 'g/dL'), Lab('Platelets', 44), Lab('INR', 2.4), Lab('Fibrinogen', 0.6, 'g/L'),
          Lab('pH', 6.98), Lab('BE', -18), Lab('Lactate', 13), Lab('iCa', 0.70), Lab('K', 6.1),
        ],
        bloodLossMl: 6200,
        products: '8 PRBC, 6 FFP, 1 platelet pool',
      ),
    ),
    Block(
      minute: 50,
      labsReady: false,
      title: 'Stand-down, closure',
      send: 'ABG, Hb, coagulation, ROTEM, creatinine',
      target: 'Lactate under 2.5 and falling; stand down MTP',
      a: Stage(
        actions: [
          'Stand down MTP; lab-guided products only',
          'Temporary abdominal closure',
          'Plan IR for pelvic angioembolization',
          'Maintain ventilation and sedation for ICU transfer',
          'Second TXA infusion running',
        ],
        vitals: Vitals(hr: 90, sys: 112, dia: 66, map: 81, spo2: 99, etco2: 36, temp: 36.4),
        clinical: 'Stable. Bleeding controlled. Abdomen temporarily closed. Pupils equal. No new products needed.',
        labs: [
          Lab('Hb', 9.6, 'g/dL'), Lab('Platelets', 110), Lab('INR', 1.2), Lab('Fibrinogen', 2.5, 'g/L'),
          Lab('pH', 7.38), Lab('BE', -2), Lab('Lactate', 2.2), Lab('iCa', 1.20), Lab('K', 4.1),
          Lab('EXTEM A5', 48, 'mm'), Lab('FIBTEM A5', 14, 'mm'),
        ],
        urine: '40 mL/10 min',
      ),
      b: Stage(
        actions: [
          'Continue MTP', 'Repeat calcium, fibrinogen and platelets', 'Pack and temporize', 'IR or ICU plan',
        ],
        vitals: Vitals(hr: 112, sys: 88, dia: 50, map: 63, spo2: 96, etco2: 28, temp: 35.4),
        clinical: 'Post-ROSC, on norepinephrine and ongoing transfusion. Pupils reactive.',
        labs: [
          Lab('Hb', 7.9, 'g/dL'), Lab('Platelets', 70), Lab('INR', 1.6), Lab('Fibrinogen', 1.5, 'g/L'),
          Lab('pH', 7.20), Lab('BE', -9), Lab('Lactate', 7.0), Lab('iCa', 1.05), Lab('K', 5.0),
        ],
        bloodLossMl: 6800,
        products: '14 PRBC, 12 FFP, 2 platelet pools, 10 cryo',
        urine: 'Anuric',
      ),
    ),
    Block(
      minute: 60,
      labsReady: false,
      title: 'Handoff',
      send: 'ABG, Hb, coagulation, ROTEM, creatinine',
      target: 'Lactate under 2.5 and falling; stand down MTP',
      a: Stage(
        actions: [
          'Structured handoff to ICU or IR (SBAR)',
          'State products given, TXA timing, outstanding labs, injuries and plan',
          'Set repeat labs: Hb, lactate, coagulation, iCa at 1 h',
          'Keep temperature above 36 °C',
        ],
        vitals: Vitals(hr: 86, sys: 118, dia: 70, map: 86, spo2: 99, temp: 36.6, note: 'Ventilated'),
        clinical: 'Transferred.',
        labs: [
          Lab('Hb', 9.8, 'g/dL'), Lab('Platelets', 118), Lab('INR', 1.2), Lab('Fibrinogen', 2.6, 'g/L'),
          Lab('Lactate', 1.8), Lab('iCa', 1.21), Lab('K', 4.0), Lab('Creatinine', 1.1),
        ],
        products: '10 PRBC, 10 FFP, 2 platelet pools, 10 cryo, TXA 1 g plus infusion, crystalloid about 1 L',
        urine: '40 mL/10 min',
      ),
      b: Stage(
        actions: [
          'Structured handoff',
          'State ongoing MTP and outstanding labs',
          'Continue resuscitation to IR or ICU',
        ],
        vitals: Vitals(hr: 105, sys: 92, dia: 54, map: 67, spo2: 97, temp: 35.6, note: 'Ventilated'),
        clinical: 'Transfer to IR with MTP still active.',
        moderatorNote: 'Persistent bleeding risk and acute kidney injury risk.',
        labs: [
          Lab('Hb', 8.4, 'g/dL'), Lab('Platelets', 76), Lab('INR', 1.5), Lab('Fibrinogen', 1.8, 'g/L'),
          Lab('Lactate', 4.5), Lab('K', 4.8), Lab('Creatinine', 1.6),
        ],
      ),
    ),
  ],
);

/// Index of the TXA bolus in [_arrivalActions]; decides ML at T+20 in Part B.
const txaActionIndex = 3;

const _arrivalActions = [
  'Recognize shock (shock index 1.3), call for help',
  'Second large-bore line or IO, arterial line',
  'Alert blood bank, blood in room',
  'TXA 1 g over 10 min',
  'Plan reduced-dose induction, vasopressor drawn up, surgeon prepped first',
  'Start warming (forced air, fluid warmer)',
];
const _arrivalVitals =
    Vitals(hr: 118, sys: 92, dia: 58, map: 69, spo2: 96, rr: 26, temp: 36.1, note: 'On 15 L mask');
const _arrivalClinical = 'Awake, anxious, GCS 15. Pale, cool, clammy. Pelvic binder on. Abdomen tender and '
    'distended. One 18G only. FAST positive.';
const _edLabs = [
  Lab('Hb', 10.2, 'g/dL'), Lab('Platelets', 188), Lab('INR', 1.2), Lab('Fibrinogen', 2.1, 'g/L'),
  Lab('BE', -5), Lab('Lactate', 3.6), Lab('iCa', 1.12),
];
const _arrival = Stage(
  actions: _arrivalActions,
  vitals: _arrivalVitals,
  clinical: _arrivalClinical,
  labs: _edLabs,
  products: '1 L crystalloid (ED)',
);
