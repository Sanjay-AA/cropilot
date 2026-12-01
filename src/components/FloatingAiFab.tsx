import React from 'react';
import { theme } from '../theme/theme';

interface FloatingAiFabProps {
  onClick: () => void;
}

export const FloatingAiFab: React.FC<FloatingAiFabProps> = ({ onClick }) => {
  return (
    <button
      onClick={onClick}
      aria-label="Open FarmBrain AI"
      style={{
        position: 'fixed',
        bottom: 82,
        right: 'max(16px, calc(50% - 190px))',
        width: 48,
        height: 48,
        borderRadius: theme.radii.pill,
        background: 'linear-gradient(135deg, #1C8D48 0%, #146A36 100%)',
        boxShadow: '0 8px 20px rgba(28, 141, 72, 0.35)',
        display: 'flex',
        alignItems: 'center',
        justifyContent: 'center',
        zIndex: 45,
        border: '2px solid rgba(255,255,255,0.85)',
      }}
    >
      <img
        src={theme.icons.fabSparkles}
        alt="FarmBrain"
        style={{ width: 22, height: 22, filter: 'brightness(0) invert(1)' }}
      />
    </button>
  );
};
