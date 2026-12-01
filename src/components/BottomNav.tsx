import React from 'react';
import type { ScreenId } from '../types/navigation';
import { theme } from '../theme/theme';

interface BottomNavProps {
  activeScreen: ScreenId;
  onNavigate: (screen: ScreenId) => void;
}

const NAV_ITEMS: { id: ScreenId; label: string; icon: string; match: ScreenId[] }[] = [
  {
    id: 'home',
    label: 'Home',
    icon: theme.icons.navHome,
    match: ['home', 'notifications', 'climate-shield', 'neuro-irrigation'],
  },
  {
    id: 'crop-doctor',
    label: 'Crop Doctor',
    icon: theme.icons.navCropDoctor,
    match: ['crop-doctor'],
  },
  {
    id: 'farmbrain-welcome',
    label: 'FarmBrain',
    icon: theme.icons.navFarmBrain,
    match: ['farmbrain-welcome', 'farmbrain-chat'],
  },
  {
    id: 'my-farm',
    label: 'My Farm',
    icon: theme.icons.navMyFarm,
    match: ['my-farm', 'farm-registration', 'add-plot', 'plot-details', 'activity-history'],
  },
];

export const BottomNav: React.FC<BottomNavProps> = ({ activeScreen, onNavigate }) => {
  return (
    <nav
      style={{
        position: 'fixed',
        bottom: 0,
        left: '50%',
        transform: 'translateX(-50%)',
        width: '100%',
        maxWidth: theme.layout.appMaxWidth,
        padding: '10px 24px 12px',
        display: 'flex',
        justifyContent: 'space-between',
        alignItems: 'center',
        backgroundColor: theme.colors.bgNavGlass,
        backdropFilter: 'blur(12px)',
        WebkitBackdropFilter: 'blur(12px)',
        borderTop: `1px solid ${theme.colors.border}`,
        zIndex: 50,
      }}
    >
      {NAV_ITEMS.map((item) => {
        const isActive = item.match.includes(activeScreen);
        return (
          <button
            key={item.id}
            onClick={() => onNavigate(item.id)}
            style={{
              display: 'flex',
              flexDirection: 'column',
              alignItems: 'center',
              gap: '4px',
              padding: '2px 6px',
              color: isActive ? theme.colors.primary : theme.colors.textMuted,
              transition: 'color 0.15s ease',
            }}
          >
            <img
              src={item.icon}
              alt={item.label}
              style={{
                width: 24,
                height: 24,
                filter: isActive
                  ? 'brightness(0) saturate(100%) invert(38%) sepia(67%) saturate(600%) hue-rotate(103deg) brightness(91%) contrast(91%)'
                  : 'brightness(0) saturate(100%) invert(48%) sepia(0%) saturate(0%) hue-rotate(174deg) brightness(94%) contrast(88%)',
              }}
            />
            <span
              style={{
                fontSize: '11px',
                fontWeight: isActive ? 700 : 500,
                lineHeight: '16.5px',
                color: isActive ? theme.colors.primary : theme.colors.textMuted,
              }}
            >
              {item.label}
            </span>
          </button>
        );
      })}
    </nav>
  );
};
