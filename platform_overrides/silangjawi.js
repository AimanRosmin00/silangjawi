(() => {
  const root = new URL('assets/assets/audio/', document.baseURI);
  const music = new Audio(new URL('music.wav', root));
  music.loop = true;
  let effect;
  window.silangJawi = {
    load() { try { return localStorage.getItem('silangjawi.v1'); } catch (_) { return null; } },
    save(data) { try { localStorage.setItem('silangjawi.v1', data); return true; } catch (_) { return false; } },
    music(volume) { music.volume = Math.max(0, Math.min(1, volume)); if (volume === 0) music.pause(); else music.play().catch(() => {}); },
    effect(correct, volume) { if (effect) effect.pause(); if (volume <= 0) return;
      effect = new Audio(new URL(correct ? 'alhamdulillah.m4a' : 'astaghfirullah.m4a', root)); effect.volume = Math.min(1, Math.max(0, volume)); effect.play().catch(() => {}); },
    speak(text) { if (!('speechSynthesis' in window)) return false;
      const voice = speechSynthesis.getVoices().find(v => /^ms([_-]|$)/i.test(v.lang));
      if (!voice) return false;
      speechSynthesis.cancel(); const line = new SpeechSynthesisUtterance(text); line.voice = voice; line.lang = 'ms-MY'; line.rate = 0.8; speechSynthesis.speak(line); return true; },
    stopSpeech() { if ('speechSynthesis' in window) speechSynthesis.cancel(); }
  };
  if ('speechSynthesis' in window) speechSynthesis.getVoices();
  document.addEventListener('visibilitychange', () => { if (document.hidden) { music.pause(); if (effect) effect.pause(); window.silangJawi.stopSpeech(); } });
})();
