import React, { useState } from 'react';
import { theme } from '../theme/theme';

interface FarmBrainChatScreenProps {
  initialPrompt?: string;
  onBack: () => void;
}

interface ChatMessage {
  id: string;
  role: 'user' | 'assistant';
  text: string;
}

export const FarmBrainChatScreen: React.FC<FarmBrainChatScreenProps> = ({ initialPrompt, onBack }) => {
  const [input, setInput] = useState('');
  const [messages, setMessages] = useState<ChatMessage[]>([
    {
      id: 'u1',
      role: 'user',
      text: initialPrompt || 'Should I irrigate my tomato crop today?',
    },
  ]);

  const handleSend = (e: React.FormEvent) => {
    e.preventDefault();
    const trimmed = input.trim();
    if (!trimmed) return;
    setMessages((prev) => [
      ...prev,
      { id: String(Date.now()), role: 'user', text: trimmed },
      {
        id: String(Date.now() + 1),
        role: 'assistant',
        text: 'Based on Plot E1 (Tomato • Flowering) with 32% soil moisture and expected evening rain, a light ~8.5 mm cycle is recommended if rainfall stays below 5 mm.',
      },
    ]);
    setInput('');
  };

  return (
    <div style={{ padding: '14px 16px 20px', display: 'flex', flexDirection: 'column', gap: '12px' }}>
      {/* Header */}
      <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}>
        <div style={{ display: 'flex', alignItems: 'center', gap: '10px' }}>
          <button
            onClick={onBack}
            aria-label="Back"
            style={{
              width: 34,
              height: 34,
              borderRadius: theme.radii.pill,
              backgroundColor: theme.colors.white,
              border: `1px solid ${theme.colors.border}`,
              display: 'flex',
              alignItems: 'center',
              justifyContent: 'center',
            }}
          >
            <img src={theme.icons.back} alt="" style={{ width: 16, height: 16 }} />
          </button>
          <img src={theme.icons.aiOrbSmall} alt="" style={{ width: 28, height: 28 }} />
          <div>
            <div style={{ fontSize: '16px', fontWeight: 600, color: theme.colors.textPrimary }}>FarmBrain AI</div>
            <div style={{ fontSize: '11px', color: theme.colors.textMuted }}>Your farming companion</div>
          </div>
        </div>
        <img src={theme.icons.more} alt="" style={{ width: 20, height: 20 }} />
      </div>

      {/* Context Pill */}
      <div
        className="card-flat"
        style={{
          padding: '8px 12px',
          display: 'flex',
          alignItems: 'center',
          justifyContent: 'space-between',
        }}
      >
        <div style={{ display: 'flex', alignItems: 'center', gap: '8px' }}>
          <img src={theme.icons.fbFarm} alt="" style={{ width: 16, height: 16 }} />
          <div>
            <div style={{ fontSize: '12px', fontWeight: 600, color: theme.colors.textPrimary }}>My Farm Context</div>
            <div style={{ fontSize: '10px', color: theme.colors.textMuted }}>Demo · Not connected</div>
          </div>
        </div>
        <span style={{ fontSize: '11px', color: theme.colors.textMuted }}>▾</span>
      </div>

      {/* Intro Demo Card */}
      <div className="card-flat" style={{ padding: '14px', display: 'flex', gap: '10px', alignItems: 'flex-start' }}>
        <img src={theme.icons.aiOrbSmall} alt="" style={{ width: 26, height: 26, flexShrink: 0 }} />
        <div>
          <div style={{ fontSize: '10px', fontWeight: 500, color: theme.colors.textMuted }}>
            FarmBrain · Demonstration
          </div>
          <div style={{ fontSize: '13px', fontWeight: 600, color: theme.colors.textPrimary, marginTop: '2px' }}>
            Let&apos;s assess whether your farm needs irrigation today.
          </div>
          <p style={{ fontSize: '12px', lineHeight: '17px', color: theme.colors.textSecondary, marginTop: '4px' }}>
            To provide useful guidance, I&apos;ll consider your crop, growth stage, recent weather and available soil
            moisture information.
          </p>
        </div>
      </div>

      {/* Conversation */}
      {messages.map((msg) =>
        msg.role === 'user' ? (
          <div key={msg.id} style={{ display: 'flex', justifyContent: 'flex-end' }}>
            <div
              style={{
                backgroundColor: theme.colors.primary,
                color: theme.colors.white,
                padding: '10px 14px',
                borderRadius: '16px 16px 4px 16px',
                fontSize: '13px',
                lineHeight: '19px',
                maxWidth: '82%',
              }}
            >
              {msg.text}
            </div>
          </div>
        ) : (
          <div key={msg.id} className="card-flat" style={{ padding: '14px', fontSize: '12.5px', lineHeight: '18px' }}>
            {msg.text}
          </div>
        )
      )}

      {/* Primary Demo Response Card */}
      <div className="card-flat" style={{ padding: '14px' }}>
        <div style={{ display: 'flex', alignItems: 'center', gap: '8px', marginBottom: '6px' }}>
          <img src={theme.icons.aiOrbSmall} alt="" style={{ width: 20, height: 20 }} />
          <span style={{ fontSize: '9px', fontWeight: 700, letterSpacing: '0.04em', color: theme.colors.textMuted }}>
            DEMO RESPONSE · NOT LIVE AI
          </span>
        </div>

        <h3 style={{ fontSize: '14px', fontWeight: 600, color: theme.colors.textPrimary }}>
          I can help you evaluate this.
        </h3>
        <p style={{ fontSize: '12.5px', lineHeight: '18px', color: theme.colors.textSecondary, marginTop: '4px' }}>
          Current weather and available soil moisture data can help determine whether irrigation may be needed.
        </p>

        <div style={{ fontSize: '12px', fontWeight: 600, color: theme.colors.textPrimary, marginTop: '10px' }}>
          Information needed
        </div>
        <ul
          style={{
            listStyle: 'none',
            fontSize: '12px',
            lineHeight: '19px',
            color: theme.colors.textSecondary,
            marginTop: '4px',
          }}
        >
          <li>• Current soil moisture.</li>
          <li>• Crop growth stage.</li>
          <li>• Recent rainfall.</li>
        </ul>

        <p style={{ fontSize: '11px', color: theme.colors.textMuted, marginTop: '8px' }}>
          Recommendations depend on the availability and reliability of farm data.
        </p>

        <div
          style={{
            display: 'flex',
            gap: '14px',
            marginTop: '12px',
            paddingTop: '10px',
            borderTop: `1px solid ${theme.colors.border}`,
          }}
        >
          <img src={theme.icons.copy} alt="Copy" style={{ width: 17, height: 17, opacity: 0.7 }} />
          <img src={theme.icons.thumbUp} alt="Helpful" style={{ width: 17, height: 17, opacity: 0.7 }} />
          <img src={theme.icons.thumbDown} alt="Not helpful" style={{ width: 17, height: 17, opacity: 0.7 }} />
          <img src={theme.icons.refresh} alt="Regenerate" style={{ width: 17, height: 17, opacity: 0.7 }} />
        </div>
      </div>

      {/* Input Bar */}
      <form
        onSubmit={handleSend}
        className="card-flat"
        style={{
          padding: '8px 12px',
          display: 'flex',
          alignItems: 'center',
          gap: '8px',
          borderRadius: theme.radii.pill,
          marginTop: '4px',
        }}
      >
        <img src={theme.icons.sparkle} alt="" style={{ width: 18, height: 18 }} />
        <input
          value={input}
          onChange={(e) => setInput(e.target.value)}
          placeholder="Continue your conversation..."
          style={{
            flex: 1,
            border: 'none',
            outline: 'none',
            fontSize: '12.5px',
            color: theme.colors.textPrimary,
            background: 'transparent',
          }}
        />
        <img src={theme.icons.attach} alt="" style={{ width: 18, height: 18, opacity: 0.7 }} />
        <img src={theme.icons.voice} alt="" style={{ width: 18, height: 18, opacity: 0.7 }} />
        <button
          type="submit"
          aria-label="Send"
          style={{
            width: 30,
            height: 30,
            borderRadius: '50%',
            backgroundColor: theme.colors.primary,
            display: 'flex',
            alignItems: 'center',
            justifyContent: 'center',
          }}
        >
          <img src={theme.icons.send} alt="" style={{ width: 15, height: 15, filter: 'brightness(0) invert(1)' }} />
        </button>
      </form>
    </div>
  );
};
