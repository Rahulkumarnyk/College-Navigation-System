import 'room_model.dart';

class CollegeData {
  static const List<RoomModel> rooms = [
    // WORKSHOP WING
    RoomModel(id:'g96', roomNo:'G-96', name:'Painting Shop',     shortName:'Painting',    type:RoomType.workshop,  mapX:130,mapY:30, mapW:105,mapH:65, nodeId:'g96', description:'Painting Shop - Workshop Wing',     dimensions:'13.15x6.65', building:'Workshop Block'),
    RoomModel(id:'g97', roomNo:'G-97', name:'Carpentry Shop',    shortName:'Carpentry',   type:RoomType.workshop,  mapX:130,mapY:103,mapW:105,mapH:72, nodeId:'g97', description:'Carpentry Shop - Workshop Wing',    dimensions:'13.15x13.15',building:'Workshop Block'),
    RoomModel(id:'g92', roomNo:'G-92', name:'Fitting Shop',      shortName:'Fitting',     type:RoomType.workshop,  mapX:14, mapY:103,mapW:108,mapH:72, nodeId:'g92', description:'Fitting Shop - Workshop Wing',      dimensions:'13.35x11.85',building:'Workshop Block'),
    RoomModel(id:'g93', roomNo:'G-93', name:'Welding Shop',      shortName:'Welding',     type:RoomType.workshop,  mapX:14, mapY:183,mapW:108,mapH:68, nodeId:'g93', description:'Welding Shop - Workshop Wing',      dimensions:'13.35x7.80', building:'Workshop Block'),
    RoomModel(id:'g94', roomNo:'G-94', name:'Smithy Shop',       shortName:'Smithy',      type:RoomType.workshop,  mapX:14, mapY:259,mapW:108,mapH:70, nodeId:'g94', description:'Smithy Shop - Workshop Wing',       dimensions:'13.35x11.75',building:'Workshop Block'),
    RoomModel(id:'g95', roomNo:'G-95', name:'Moulding Shop',     shortName:'Moulding',    type:RoomType.workshop,  mapX:14, mapY:337,mapW:108,mapH:62, nodeId:'g95', description:'Moulding Shop - Workshop Wing',     dimensions:'13.35x11.85',building:'Workshop Block'),
    RoomModel(id:'g99', roomNo:'G-99', name:'Machine Shop',      shortName:'Machine',     type:RoomType.workshop,  mapX:130,mapY:183,mapW:148,mapH:145,nodeId:'g99', description:'Main Machine Shop - Workshop Wing', dimensions:'13.15x28.00',building:'Workshop Block'),
    RoomModel(id:'g84', roomNo:'G-84', name:'Production Lab',    shortName:'Production',  type:RoomType.lab,       mapX:248,mapY:337,mapW:80, mapH:62, nodeId:'g84', description:'Production Laboratory',             dimensions:'5.60x4.75',  building:'Workshop Block'),
    RoomModel(id:'g89', roomNo:'G-89/90',name:'Store G-89/90',  shortName:'Store G-89',  type:RoomType.store,     mapX:14, mapY:407,mapW:180,mapH:55, nodeId:'g89', description:'Store Room - Workshop Block',                          building:'Workshop Block'),
    // CENTER LEFT LABS
    RoomModel(id:'g29', roomNo:'G-29', name:'Innovation Room',   shortName:'Innovation',  type:RoomType.other,     mapX:345,mapY:90, mapW:88, mapH:68, nodeId:'g29', description:'Innovation Room',                  dimensions:'9.10x10.30', building:'Lab Block'),
    RoomModel(id:'g27', roomNo:'G-27', name:'Mineral Lab',       shortName:'Mineral Lab', type:RoomType.lab,       mapX:345,mapY:166,mapW:88, mapH:70, nodeId:'g27', description:'Mineral Laboratory',               dimensions:'9.10x18.20', building:'Lab Block'),
    RoomModel(id:'g38', roomNo:'G-38', name:'Class Room G-38',   shortName:'Class G-38',  type:RoomType.classroom, mapX:345,mapY:244,mapW:88, mapH:68, nodeId:'g38', description:'Class Room G-38',                                          building:'Lab Block'),
    RoomModel(id:'g50', roomNo:'G-50', name:'Conference Hall',   shortName:'Conference',  type:RoomType.other,     mapX:345,mapY:320,mapW:88, mapH:55, nodeId:'g50', description:'Conference Hall',                  dimensions:'12.50x11.40',building:'Lab Block'),
    RoomModel(id:'g51', roomNo:'G-51', name:'Design Lab',        shortName:'Design Lab',  type:RoomType.lab,       mapX:345,mapY:383,mapW:88, mapH:63, nodeId:'g51', description:'Design and Drawing Lab',           dimensions:'13.80x11.41',building:'Lab Block'),
    // CENTER MAIN LABS
    RoomModel(id:'g17', roomNo:'G-17', name:'A.C. Lab',          shortName:'A.C. Lab',    type:RoomType.lab,       mapX:441,mapY:90, mapW:97, mapH:73, nodeId:'g17', description:'A.C. Laboratory',                  dimensions:'9.10x17.90', building:'Lab Block'),
    RoomModel(id:'g16', roomNo:'G-16', name:'Lab G-16',          shortName:'Lab G-16',    type:RoomType.lab,       mapX:441,mapY:171,mapW:97, mapH:65, nodeId:'g16', description:'Laboratory G-16',                  dimensions:'9.10x8.85',  building:'Lab Block'),
    RoomModel(id:'g15', roomNo:'G-15', name:'S.P. Machine Lab',  shortName:'SP Machine',  type:RoomType.lab,       mapX:441,mapY:244,mapW:97, mapH:73, nodeId:'g15', description:'S.P. Machine Lab',                 dimensions:'9.10x11.80', building:'Lab Block'),
    RoomModel(id:'g14', roomNo:'G-14', name:'H.V. Lab',          shortName:'H.V. Lab',    type:RoomType.lab,       mapX:441,mapY:325,mapW:97, mapH:65, nodeId:'g14', description:'High Voltage Lab',                 dimensions:'9.10x8.75',  building:'Lab Block'),
    RoomModel(id:'g21', roomNo:'G-21', name:'Store Room G-21',   shortName:'Store G-21',  type:RoomType.store,     mapX:441,mapY:398,mapW:97, mapH:42, nodeId:'g21', description:'Store Room G-21',                                          building:'Lab Block'),
    // RIGHT BLOCK
    RoomModel(id:'g32', roomNo:'G-32', name:'HOD Mining Dept',   shortName:'HOD Mining',  type:RoomType.office,    mapX:546,mapY:15, mapW:95, mapH:55, nodeId:'g32', description:'HOD Mining Engineering',                                   building:'Lab Block'),
    RoomModel(id:'g18', roomNo:'G-18', name:'WS Electrical Dept',shortName:'WS Elec',     type:RoomType.office,    mapX:546,mapY:78, mapW:168,mapH:108,nodeId:'g18', description:'Workshop Electrical Dept',         dimensions:'16.45x17.00',building:'Admin Block'),
    RoomModel(id:'g10', roomNo:'G-10', name:'Stage / Auditorium',shortName:'Stage',        type:RoomType.other,     mapX:546,mapY:146,mapW:245,mapH:180,nodeId:'g10', description:'Main Stage / Auditorium',          dimensions:'16.00x8.00', building:'Admin Block'),
    RoomModel(id:'g9',  roomNo:'G-9',  name:'Account Office',    shortName:'Account',     type:RoomType.office,    mapX:800,mapY:146,mapW:92, mapH:74, nodeId:'g9',  description:'Account Office',                   dimensions:'7.55x13.20', building:'Admin Block'),
    RoomModel(id:'g8',  roomNo:'G-8',  name:'Store Room G-8',    shortName:'Store G-8',   type:RoomType.store,     mapX:800,mapY:228,mapW:92, mapH:42, nodeId:'g8',  description:'Store Room G-8',                                           building:'Admin Block'),
    RoomModel(id:'g6',  roomNo:'G-6',  name:'Office G-6',        shortName:'Office G-6',  type:RoomType.office,    mapX:800,mapY:278,mapW:92, mapH:70, nodeId:'g6',  description:'Office G-6',                       dimensions:'7.55x11.90', building:'Admin Block'),
    RoomModel(id:'g4',  roomNo:'G-4',  name:'Principal Chamber', shortName:'Principal',   type:RoomType.office,    mapX:800,mapY:356,mapW:108,mapH:70, nodeId:'g4',  description:'Principal Chamber',                dimensions:'7.60x10.40', building:'Admin Block'),
    RoomModel(id:'g5g3',roomNo:'G-3/G-5',name:'Exam Control',   shortName:'Exam Control',type:RoomType.office,    mapX:900,mapY:146,mapW:82, mapH:180,nodeId:'g5g3',description:'Exam Control Room and Store',                              building:'Admin Block'),
    RoomModel(id:'g49', roomNo:'G-49', name:'Library',           shortName:'Library',     type:RoomType.other,     mapX:900,mapY:356,mapW:188,mapH:110,nodeId:'g49', description:'College Library',                                          building:'Admin Block'),
    // MAIN CORRIDOR
    RoomModel(id:'g12', roomNo:'G-12', name:'Exam Control Room', shortName:'Exam Room',   type:RoomType.office,    mapX:546,mapY:450,mapW:92, mapH:52, nodeId:'g12', description:'Exam Control Room',                dimensions:'8.85x6.00',  building:'Main Block'),
    RoomModel(id:'g13', roomNo:'G-13', name:'Staff Room',        shortName:'Staff Room',  type:RoomType.office,    mapX:645,mapY:450,mapW:92, mapH:52, nodeId:'g13', description:'Staff Room',                       dimensions:'8.85x6.00',  building:'Main Block'),
    RoomModel(id:'g22', roomNo:'G-22', name:'Control Room',      shortName:'Control',     type:RoomType.office,    mapX:744,mapY:450,mapW:88, mapH:52, nodeId:'g22', description:'Control Room',                     dimensions:'6.40x6.00',  building:'Main Block'),
    // LOWER CLASSROOMS
    RoomModel(id:'g24', roomNo:'G-24', name:'Class Room G-24',   shortName:'Class G-24',  type:RoomType.classroom, mapX:546,mapY:510,mapW:92, mapH:60, nodeId:'g24', description:'Class Room G-24',                  dimensions:'9.95x6.00',  building:'Main Block'),
    RoomModel(id:'g23', roomNo:'G-23', name:'Class Room G-23',   shortName:'Class G-23',  type:RoomType.classroom, mapX:645,mapY:510,mapW:92, mapH:60, nodeId:'g23', description:'Class Room G-23',                  dimensions:'9.95x6.00',  building:'Main Block'),
    RoomModel(id:'g11', roomNo:'G-11', name:'Class Room G-11',   shortName:'Class G-11',  type:RoomType.classroom, mapX:744,mapY:510,mapW:88, mapH:60, nodeId:'g11', description:'Class Room G-11',                  dimensions:'9.95x6.00',  building:'Main Block'),
    // CIVIL LABS
    RoomModel(id:'g39', roomNo:'G-39', name:'Chemistry Lab',     shortName:'Chemistry',   type:RoomType.lab,       mapX:345,mapY:455,mapW:88, mapH:90, nodeId:'g39', description:'Chemistry Laboratory',             dimensions:'9.00x10.20', building:'Civil Block'),
    RoomModel(id:'g41', roomNo:'G-41', name:'A.M.T. Lab',        shortName:'AMT Lab',     type:RoomType.lab,       mapX:345,mapY:553,mapW:88, mapH:70, nodeId:'g41', description:'A.M.T. Laboratory',               dimensions:'5.20x15.20', building:'Civil Block'),
    RoomModel(id:'g63', roomNo:'G-63', name:'Concrete Lab',      shortName:'Concrete',    type:RoomType.lab,       mapX:441,mapY:550,mapW:97, mapH:85, nodeId:'g63', description:'Concrete Laboratory',              dimensions:'9.05x17.90', building:'Civil Block'),
    RoomModel(id:'g64', roomNo:'G-64', name:'Transportation Lab',shortName:'Transport',   type:RoomType.lab,       mapX:441,mapY:643,mapW:97, mapH:55, nodeId:'g64', description:'Transportation Laboratory',                                building:'Civil Block'),
    RoomModel(id:'g56', roomNo:'G-56', name:'Soil Mechanics Lab',shortName:'Soil Mech',   type:RoomType.lab,       mapX:345,mapY:631,mapW:88, mapH:65, nodeId:'g56', description:'Soil Mechanics Lab',              dimensions:'9.05x17.80', building:'Civil Block'),
    RoomModel(id:'g68', roomNo:'G-68', name:'Civil Library',     shortName:'Civil Lib',   type:RoomType.other,     mapX:345,mapY:703,mapW:188,mapH:42, nodeId:'g68', description:'Civil Engineering Library',                                building:'Civil Block'),
    // MECH TOP ROW
    RoomModel(id:'g57', roomNo:'G-57/58',name:'Steam Engg Lab',  shortName:'Steam Lab',   type:RoomType.lab,       mapX:720,mapY:15, mapW:130,mapH:60, nodeId:'g57', description:'Steam Engineering Lab',            dimensions:'17.00x13.75',building:'Mech Block'),
    RoomModel(id:'g55', roomNo:'G-55', name:'HMT Lab',           shortName:'HMT Lab',     type:RoomType.lab,       mapX:720,mapY:83, mapW:130,mapH:68, nodeId:'g55', description:'Heat and Mass Transfer Lab',      dimensions:'12.10x14.00',building:'Mech Block'),
    RoomModel(id:'g35', roomNo:'G-35', name:'Engg Machine Lab',  shortName:'Mach G-35',   type:RoomType.lab,       mapX:858,mapY:15, mapW:105,mapH:55, nodeId:'g35', description:'Engineering Machine Lab',         dimensions:'12.20x9.10', building:'Mech Block'),
    RoomModel(id:'g36', roomNo:'G-36', name:'Mech Lab G-36',     shortName:'Mech G-36',   type:RoomType.lab,       mapX:858,mapY:78, mapW:105,mapH:58, nodeId:'g36', description:'Mechanical Lab G-36',             dimensions:'13.30x9.10', building:'Mech Block'),
    RoomModel(id:'g52', roomNo:'G-52', name:'IC Engine Lab',     shortName:'IC Engine',   type:RoomType.lab,       mapX:970,mapY:15, mapW:118,mapH:105,nodeId:'g52', description:'IC Engine Lab',                                           building:'Mech Block'),
    RoomModel(id:'g53', roomNo:'G-53/54',name:'Store G-53/54',  shortName:'Store G-53',  type:RoomType.store,     mapX:970,mapY:127,mapW:118,mapH:55, nodeId:'g53', description:'Store Room G-53/54',                                       building:'Mech Block'),
    // HYDRAULIC
    RoomModel(id:'g70', roomNo:'G-70', name:'Hydraulic Lab',     shortName:'Hydraulic',   type:RoomType.lab,       mapX:14, mapY:490,mapW:230,mapH:85, nodeId:'g70', description:'Hydraulic Laboratory',            dimensions:'29.85x9.10', building:'Civil Block'),
  ];

  static List<RoomModel> search(String q) {
    if (q.trim().isEmpty) return [];
    final s = q.toLowerCase();
    return rooms.where((r) =>
      r.name.toLowerCase().contains(s) ||
      r.roomNo.toLowerCase().contains(s) ||
      r.type.label.toLowerCase().contains(s) ||
      (r.building?.toLowerCase().contains(s) ?? false) ||
      r.description.toLowerCase().contains(s)
    ).toList();
  }

  static RoomModel? byId(String id) {
    try { return rooms.firstWhere((r) => r.id == id); }
    catch (_) { return null; }
  }
}
