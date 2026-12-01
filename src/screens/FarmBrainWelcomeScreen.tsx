import React, { useState } from 'react';
import { theme } from '../theme/theme';

interface FarmBrainWelcomeScreenProps {
  onStartChat: (initialPrompt?: string) => void;
}

const SUGGESTED_PROMPTS = [
  { title: 'Irrigation', prompt: 'Should I irrigate today?', icon: theme.icons.fbDrop },
  { title: 'Spray Advisory', prompt: 'Is it safe to spray?', icon: theme.icons.fbSpray },
  { title: 'Crop Health', prompt: 'How is my crop doing?', icon: theme.icons.fbLeaf },
  { title: 'Weather', prompt: 'What is the forecast?', icon: theme.icons.fbWeather },
  { title: 'Crop Guidance', prompt: 'What should I monitor?', icon: theme.icons.fbSprout },
  { title: 'Farm Insights', prompt: 'Review my farm.', icon: theme.icons.fbFarm },
];

export const FarmBrainWelcomeScreen: React.FC<FarmBrainWelcomeScreenProps> = ({ onStartChat }) => {
  const [input, setInput] = useState('');

  const handleSubmit = (e: React.FormEvent) => {
    e.preventDefault();
    onStartChat(input.trim() || 'Should I irrigate my tomato crop today?');
  };

  return (
    <div style={{ padding: '14px 16px 24px', display: 'flex', flexDirection: 'column', gap: '14px' }}>
      {/* Top Bar */}
      <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}>
        <div>
          <div style={{ fontSize: '10px', fontWeight: 600, letterSpacing: '0.16em', color: theme.colors.textMuted }}>
            C R O P I L O T
          </div>
          <div style={{ fontSize: '18px', fontWeight: 600, color: theme.colors.textPrimary }}>FarmBrain AI</div>
        </div>
        <button
          onClick={() => onStartChat()}
          aria-label="Chat history"
          style={{
            width: 36,
            height: 36,
            borderRadius: theme.radii.pill,
            backgroundColor: theme.colors.white,
            border: `1px solid ${theme.colors.border}`,
            display: 'flex',
            alignItems: 'center',
            justifyContent: 'center',
          }}
        >
          <img src={theme.icons.history} alt="" style={{ width: 20, height: 20 }} />
        </button>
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

      {/* Orb & Welcome Copy */}
      <div style={{ textAlign: 'center', padding: '6px 0' }}>
        <img
          src={theme.icons.aiOrbLarge}
          alt="FarmBrain AI Orb"
          style={{ width: '100%', maxWidth: '300px', height: 'auto', margin: '0 auto' }}
        />
        <h1
          style={{
            fontSize: '28px',
            fontWeight: 600,
            lineHeight: '32px',
            letterSpacing: '-0.035em',
            color: theme.colors.textPrimary,
            marginTop: '6px',
          }}
        >
          Hello, Farmer!
        </h1>
        <h2
          style={{
            fontSize: '18px',
            fontWeight: 500,
            lineHeight: '24px',
            color: theme.colors.textPrimary,
            marginTop: '4px',
          }}
        >
          How can I help you today?
        </h2>
        <p style={{ fontSize: '12px', lineHeight: '17px', color: theme.colors.textMuted, marginTop: '4px' }}>
          Your intelligent companion for
          <br />
          smarter farming decisions.
        </p>
      </div>

      {/* Things you can ask */}
      <div>
        <h3 style={{ fontSize: '14px', fontWeight: 600, color: theme.colors.textPrimary, marginBottom: '10px' }}>
          Things you can ask
        </h3>
        <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: '10px' }}>
          {SUGGESTED_PROMPTS.map((item) => (
            <button
              key={item.title}
              onClick={() => onStartChat(item.prompt)}
              className="card-flat"
              style={{
                padding: '12px',
                textAlign: 'left',
                display: 'flex',
                flexDirection: 'column',
                gap: '6px',
              }}
            >
              <img src={item.icon} alt="" style={{ width: 16, height: 16 }} />
              <div style={{ fontSize: '12.5px', fontWeight: 600, color: theme.colors.textPrimary }}>
                {item.title}
              </div>
              <div style={{ fontSize: '11px', color: theme.colors.textMuted }}>{item.prompt}</div>
            </button>
          ))}
        </div>
      </div>

      {/* Prompt Input */}
      <form
        onSubmit={handleSubmit}
        className="card-flat"
        style={{
          padding: '8px 12px',
          display: 'flex',
          alignItems: 'center',
          gap: '8px',
          borderRadius: theme.radii.pill,
        }}
      >
        <img src={theme.icons.sparkle} alt="" style={{ width: 18, height: 18 }} />
        <input
          value={input}
          onChange={(e) => setInput(e.target.value)}
          placeholder="Ask FarmBrain anything..."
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
