import React, { useState } from 'react';
import { theme } from '../theme/theme';
import { NOTIFICATIONS_DATA } from '../data/mockData';

interface NotificationsScreenProps {
  onBack: () => void;
}

const FILTERS = ['All', 'Alerts', 'Updates', 'Recommendations'] as const;

export const NotificationsScreen: React.FC<NotificationsScreenProps> = ({ onBack }) => {
  const [activeFilter, setActiveFilter] = useState<(typeof FILTERS)[number]>('All');

  return (
    <div style={{ padding: '14px 16px 24px' }}>
      <div style={{ display: 'flex', alignItems: 'center', gap: '10px', marginBottom: '6px' }}>
        <button
          onClick={onBack}
          aria-label="Go back"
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
          <img src={theme.icons.back} alt="Back" style={{ width: 16, height: 16 }} />
        </button>
      </div>

      <h1
        style={{
          fontSize: '28px',
          fontWeight: 700,
          lineHeight: '35px',
          letterSpacing: '-0.025em',
          color: theme.colors.textPrimary,
          marginTop: '4px',
        }}
      >
        Notifications
      </h1>
      <p
        style={{
          fontSize: '13.5px',
          lineHeight: '20.25px',
          color: '#71717A',
          marginTop: '4px',
        }}
      >
        Farm updates, alerts and recommendations
      </p>

      {/* Filter Pills */}
      <div
        style={{
          display: 'flex',
          gap: '8px',
          overflowX: 'auto',
          padding: '14px 0 8px',
        }}
      >
        {FILTERS.map((filter) => {
          const isActive = activeFilter === filter;
          return (
            <button
              key={filter}
              onClick={() => setActiveFilter(filter)}
              style={{
                padding: '7px 14px',
                borderRadius: theme.radii.pill,
                backgroundColor: isActive ? theme.colors.primary : theme.colors.white,
                color: isActive ? theme.colors.white : theme.colors.textSecondary,
                border: isActive ? 'none' : `1px solid ${theme.colors.borderGray}`,
                fontSize: '12px',
                fontWeight: 600,
                whiteSpace: 'nowrap',
                boxShadow: isActive ? theme.shadows.subtle : 'none',
              }}
            >
              {filter}
            </button>
          );
        })}
      </div>

      {/* Notification Groups */}
      <div style={{ display: 'flex', flexDirection: 'column', gap: '18px', marginTop: '10px' }}>
        {NOTIFICATIONS_DATA.map((group) => {
          const filtered =
            activeFilter === 'All'
              ? group.items
              : group.items.filter((item) => item.type === activeFilter);
          if (filtered.length === 0) return null;

          return (
            <div key={group.group}>
              <h2
                style={{
                  fontSize: '12px',
                  fontWeight: 700,
                  color: theme.colors.textSecondary,
                  marginBottom: '10px',
                  letterSpacing: '0.01em',
                }}
              >
                {group.group}
              </h2>
              <div style={{ display: 'flex', flexDirection: 'column', gap: '10px' }}>
                {filtered.map((item) => (
                  <div
                    key={item.id}
                    className="card-flat"
                    style={{
                      padding: '14px',
                      display: 'flex',
                      gap: '12px',
                      alignItems: 'flex-start',
                    }}
                  >
                    <div
                      style={{
                        width: 34,
                        height: 34,
                        borderRadius: '10px',
                        backgroundColor: item.badgeColor,
                        display: 'flex',
                        alignItems: 'center',
                        justifyContent: 'center',
                        flexShrink: 0,
                      }}
                    >
                      <span
                        style={{
                          width: 10,
                          height: 10,
                          borderRadius: '50%',
                          backgroundColor: item.accentColor,
                        }}
                      />
                    </div>
                    <div style={{ flex: 1 }}>
                      <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', gap: '8px' }}>
                        <span
                          style={{
                            fontSize: '13.5px',
                            fontWeight: 700,
                            color: theme.colors.textPrimary,
                          }}
                        >
                          {item.title}
                        </span>
                        <span style={{ fontSize: '10.5px', color: theme.colors.textLight, whiteSpace: 'nowrap' }}>
                          {item.time}
                        </span>
                      </div>
                      <p
                        style={{
                          fontSize: '12px',
                          lineHeight: '17.5px',
                          color: theme.colors.textSecondary,
                          marginTop: '4px',
                        }}
                      >
                        {item.body}
                      </p>
                    </div>
                  </div>
                ))}
              </div>
            </div>
          );
        })}
      </div>
    </div>
  );
};
