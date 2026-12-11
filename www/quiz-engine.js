export function shuffle(items) {
  const copy = [...(items || [])];
  for (let i = copy.length - 1; i > 0; i--) {
    const j = Math.floor(Math.random() * (i + 1));
    [copy[i], copy[j]] = [copy[j], copy[i]];
  }
  return copy;
}

export function makeQuiz(bank, grade, subject, mode = 'practice') {
  const required = mode === 'exam' ? 20 : 10;
  const pool = (bank || []).filter(q => Number(q.grade) === Number(grade) && q.subject === subject);
  if (pool.length < required) return [];
  return shuffle(pool).slice(0, required).map(question => {
    const q = structuredClone(question);
    if (q.type === 'mc') {
      const options = q.options.map((value, index) => ({ value, correct: index === q.correctIndex }));
      q.options = shuffle(options);
      q.correctIndex = q.options.findIndex(option => option.correct);
      q.options = q.options.map(option => option.value);
    }
    if (q.type === 'matching') q.rightOptions = shuffle(q.rightOptions || q.pairs.map(pair => pair.right));
    return q;
  });
}

export function gradeQuestion(question, answer) {
  if (!question) return false;
  if (question.type === 'mc') return Number.isInteger(answer) && answer === question.correctIndex;
  if (question.type === 'tf') return typeof answer === 'boolean' && answer === question.correct;
  if (question.type === 'matching') {
    if (!answer || typeof answer !== 'object') return false;
    return question.pairs.every(pair => answer[pair.left] === pair.right);
  }
  return false;
}
