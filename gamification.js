export const SUBJECT_SKILLS = {
  matematika: ['Number Sense', 'Operasi Hitung', 'Pecahan & Desimal', 'Geometri', 'Pemecahan Masalah'],
  bahasa: ['Membaca Kritis', 'Kosakata', 'Tata Bahasa', 'Menulis', 'Komunikasi'],
  ipas: ['Observasi', 'Sains Dasar', 'Eksperimen', 'Lingkungan', 'Analisis'],
  pancasila: ['Nilai Pancasila', 'Toleransi', 'Musyawarah', 'Tanggung Jawab', 'Kewargaan']
};

export const ACHIEVEMENTS = [
  ['first-steps','Langkah Pertama','Selesaikan kuis pertamamu.','🌱'],
  ['perfect-10','Nyaris Sempurna','Raih nilai 100% dalam satu kuis.','🎯'],
  ['quiz-5','Quiz Explorer','Selesaikan 5 kuis.','🧭'],
  ['quiz-25','Knowledge Seeker','Selesaikan 25 kuis.','📚'],
  ['study-10','Pembelajar Aktif','Pelajari 10 materi.','🔎'],
  ['streak-3','Konsisten','Belajar selama 3 hari berturut-turut.','🔥'],
  ['streak-7','Disiplin Mingguan','Belajar selama 7 hari berturut-turut.','⚡'],
  ['xp-500','XP Collector','Kumpulkan 500 XP.','✨'],
  ['xp-2000','XP Master','Kumpulkan 2.000 XP.','💎'],
  ['all-subjects','All-Rounder','Selesaikan kuis pada semua mata pelajaran.','🌈'],
  ['flashcard-10','Memory Builder','Kuasai sedikitnya 10 kartu flashcard.','🧠'],
  ['shop-first','First Collection','Tukar satu item di Reward Shop.','🎁']
];

export const SHOP = [
  { id:'frame-neon', name:'Neon Frame', desc:'Bingkai profil bercahaya.', icon:'🟣', price:80 },
  { id:'title-scholar', name:'Title: Scholar', desc:'Gelar untuk profil pembelajar.', icon:'🎓', price:120 },
  { id:'theme-starlight', name:'Starlight Theme', desc:'Koleksi kosmetik tema.', icon:'🌌', price:150 },
  { id:'title-legend', name:'Title: Legend', desc:'Gelar pencapaian tingkat lanjut.', icon:'🏆', price:250 },
  { id:'avatar-orbit', name:'Orbit Avatar', desc:'Aksen avatar bertema orbit.', icon:'🪐', price:180 },
  { id:'badge-comet', name:'Comet Badge', desc:'Lencana kosmetik komet.', icon:'☄️', price:100 }
];

export function levelInfo(totalXP = 0) {
  let xp = Math.max(0, Number(totalXP) || 0);
  let level = 1;
  let needed = 100;
  while (xp >= needed && level < 999) {
    xp -= needed;
    level += 1;
    needed = 100 + (level - 1) * 25;
  }
  const tier = level >= 50 ? 'Mythic' : level >= 35 ? 'Legend' : level >= 20 ? 'Diamond' : level >= 10 ? 'Platinum' : level >= 5 ? 'Gold' : level >= 2 ? 'Silver' : 'Bronze';
  return { level, tier, current: xp, needed, progress: Math.round((xp / needed) * 100) };
}

export function earnedAchievements(state) {
  const subjects = new Set((state.history || []).map(item => item.subject));
  const tests = {
    'first-steps': () => state.quizCount >= 1,
    'perfect-10': () => (state.history || []).some(item => item.score === 100),
    'quiz-5': () => state.quizCount >= 5,
    'quiz-25': () => state.quizCount >= 25,
    'study-10': () => state.studyCount >= 10,
    'streak-3': () => state.streak >= 3,
    'streak-7': () => state.streak >= 7,
    'xp-500': () => state.xp >= 500,
    'xp-2000': () => state.xp >= 2000,
    'all-subjects': () => ['matematika','bahasa','ipas','pancasila'].every(subject => subjects.has(subject)),
    'flashcard-10': () => (state.flashcardsKnown || 0) >= 10,
    'shop-first': () => (state.inventory || []).length >= 1
  };
  return ACHIEVEMENTS.filter(item => tests[item[0]]?.());
}
