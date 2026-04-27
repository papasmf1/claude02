const { validateEmail } = require('./validateEmail');

describe('validateEmail', () => {
  describe('유효한 이메일', () => {
    test('일반적인 이메일은 { valid: true }를 반환한다', () => {
      expect(validateEmail('user@example.com')).toEqual({ valid: true });
    });

    test('서브도메인이 있는 이메일도 유효하다', () => {
      expect(validateEmail('user@mail.example.com')).toEqual({ valid: true });
    });

    test('숫자와 특수문자가 포함된 로컬파트도 유효하다', () => {
      expect(validateEmail('user.name+tag@example.co.kr')).toEqual({ valid: true });
    });
  });

  describe('null / 빈 문자열', () => {
    test('null이면 { valid: false }를 반환한다', () => {
      const result = validateEmail(null);
      expect(result.valid).toBe(false);
      expect(result.reason).toBeDefined();
    });

    test('빈 문자열이면 { valid: false }를 반환한다', () => {
      const result = validateEmail('');
      expect(result.valid).toBe(false);
      expect(result.reason).toBeDefined();
    });

    test('undefined이면 { valid: false }를 반환한다', () => {
      const result = validateEmail(undefined);
      expect(result.valid).toBe(false);
      expect(result.reason).toBeDefined();
    });
  });

  describe('@ 포함 여부', () => {
    test('@가 없으면 { valid: false }를 반환한다', () => {
      const result = validateEmail('userexample.com');
      expect(result.valid).toBe(false);
      expect(result.reason).toMatch(/@/);
    });
  });

  describe('@ 앞뒤 문자 존재 여부', () => {
    test('@가 맨 앞에 오면 { valid: false }를 반환한다', () => {
      const result = validateEmail('@example.com');
      expect(result.valid).toBe(false);
      expect(result.reason).toBeDefined();
    });

    test('@가 맨 뒤에 오면 { valid: false }를 반환한다', () => {
      const result = validateEmail('user@');
      expect(result.valid).toBe(false);
      expect(result.reason).toBeDefined();
    });
  });

  describe('도메인에 점 포함 여부', () => {
    test('도메인에 점이 없으면 { valid: false }를 반환한다', () => {
      const result = validateEmail('user@examplecom');
      expect(result.valid).toBe(false);
      expect(result.reason).toBeDefined();
    });

    test('도메인이 점으로 끝나면 { valid: false }를 반환한다', () => {
      const result = validateEmail('user@example.');
      expect(result.valid).toBe(false);
      expect(result.reason).toBeDefined();
    });

    test('도메인이 점으로 시작하면 { valid: false }를 반환한다', () => {
      const result = validateEmail('user@.com');
      expect(result.valid).toBe(false);
      expect(result.reason).toBeDefined();
    });
  });

  describe('엣지 케이스', () => {
    test('+ 특수문자가 포함된 이메일은 유효하다 (user+tag@domain.com)', () => {
      expect(validateEmail('user+tag@domain.com')).toEqual({ valid: true });
    });

    test('도메인에 연속된 점이 있으면 { valid: false }를 반환한다', () => {
      const result = validateEmail('user@domain..com');
      expect(result.valid).toBe(false);
      expect(result.reason).toBeDefined();
    });

    test('254자를 초과하는 이메일은 { valid: false }를 반환한다', () => {
      const local = 'a'.repeat(243);
      const email = `${local}@example.com`; // 총 255자
      const result = validateEmail(email);
      expect(result.valid).toBe(false);
      expect(result.reason).toBeDefined();
    });
  });

  describe('공백 불가', () => {
    test('이메일에 공백이 포함되면 { valid: false }를 반환한다', () => {
      const result = validateEmail('user @example.com');
      expect(result.valid).toBe(false);
      expect(result.reason).toMatch(/공백/);
    });

    test('앞뒤 공백이 있으면 { valid: false }를 반환한다', () => {
      const result = validateEmail(' user@example.com ');
      expect(result.valid).toBe(false);
      expect(result.reason).toMatch(/공백/);
    });
  });
});
