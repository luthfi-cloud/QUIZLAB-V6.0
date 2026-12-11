const STORAGE_KEY = 'quizlab.v6.state';
const VERSION = 6;
const freshState = () => ({
  version: VERSION,
  profile: { name: 'Learner', title: 'Rookie', reducedMotion: false },
  settings: { largeText: false, reminders: false, theme: 'aurora' },
  xp: 0, coins: 0, quizCount: 0, answered: 0, correct: 0,
  studyCount: 0, streak: 0, lastStudyDate: null,
  history: [], mistakes: [], bookmarks: [], completedMaterials: [],
  inventory: [], seasonXP: 0, skillXP: { matematika: 0, bahasa: 0, ipas: 0, pancasila: 0 },
  quests: { quiz: 0, material: 0, flashcard: 0 }, questClaims: [], questDate: null,
  claimedMilestones: [], exploredSkills: false
});

function mergeState(saved) {
  const base = freshState();
  if (!saved || typeof saved !== 'object') return base;
  const merged = { ...base, ...saved };
  merged.profile = { ...base.profile, ...(saved.profile || {}) };
  merged.settings = { ...base.settings, ...(saved.settings || {}) };
  merged.quests = { ...base.quests, ...(saved.quests || {}) };
  merged.skillXP = { ...base.skillXP, ...(saved.skillXP || {}) };
  for (const key of ['history','mistakes','bookmarks','completedMaterials','inventory','questClaims','claimedMilestones']) {
    if (!Array.isArray(merged[key])) merged[key] = [];
  }
  for (const key of ['xp','coins','quizCount','answered','correct','studyCount','streak','seasonXP']) {
    const value = Number(merged[key]); merged[key] = Number.isFinite(value) && value >= 0 ? value : 0;
  }
  merged.version = VERSION;
  return merged;
}

export function loadState() {
  if (typeof localStorage === 'undefined') return freshState();
  try {
    const raw = localStorage.getItem(STORAGE_KEY);
    if (!raw) return freshState();
    return mergeState(JSON.parse(raw));
  } catch (error) {
    console.warn('QuizLab: local state could not be read; using fresh state.', error);
    return freshState();
  }
}

export function saveState(state) {
  if (typeof localStorage === 'undefined') return;
  try { localStorage.setItem(STORAGE_KEY, JSON.stringify(mergeState(state))); }
  catch (error) { console.warn('QuizLab: unable to save local state.', error); }
}

export function resetState() {
  const state = freshState();
  if (typeof localStorage === 'undefined') return state;
  try { localStorage.removeItem(STORAGE_KEY); } catch (error) { console.warn(error); }
  return state;
}

export function exportState(state) {
  return JSON.stringify({ app: 'QuizLab', version: VERSION, exportedAt: new Date().toISOString(), state: mergeState(state) }, null, 2);
}

export function importState(input) {
  const parsed = typeof input === 'string' ? JSON.parse(input) : input;
  const candidate = parsed?.state && typeof parsed.state === 'object' ? parsed.state : parsed;
  if (!candidate || typeof candidate !== 'object') throw new Error('Format backup tidak valid.');
  const state = mergeState(candidate);
  saveState(state);
  return state;
}
