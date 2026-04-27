function validateEmail(email) {
  if (email == null || email === '') {
    return { valid: false, reason: '이메일을 입력해주세요.' };
  }

  if (/\s/.test(email)) {
    return { valid: false, reason: '공백을 포함할 수 없습니다.' };
  }

  if (!email.includes('@')) {
    return { valid: false, reason: '@가 포함되어야 합니다.' };
  }

  const [local, domain] = email.split('@');

  if (!local) {
    return { valid: false, reason: '@앞에 문자가 있어야 합니다.' };
  }

  if (!domain) {
    return { valid: false, reason: '@뒤에 문자가 있어야 합니다.' };
  }

  if (!domain.includes('.') || domain.startsWith('.') || domain.endsWith('.') || domain.includes('..')) {
    return { valid: false, reason: '도메인에 점(.)이 올바르게 포함되어야 합니다.' };
  }

  if (email.length > 254) {
    return { valid: false, reason: '이메일은 254자를 초과할 수 없습니다.' };
  }

  return { valid: true };
}

module.exports = { validateEmail };
