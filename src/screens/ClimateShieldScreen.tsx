import React, { useState } from 'react';
import { theme } from '../theme/theme';
import type { ScreenId } from '../types/navigation';
import { GreetingHeader } from '../components/TopBar';
import { HOURLY_FORECAST, WEEKLY_FORECAST, USER_PROFILE } from '../data/mockData';

interface ClimateShieldScreenProps {
  onNavigate: (screen: ScreenId) => void;
}

export const ClimateShieldScreen: React.FC<ClimateShieldScreenProps> = ({ onNavigate }) => {
  const [selectedPlot, setSelectedPlot] = useState('E1');
  const [showFullForecast, setShowFullForecast] = useState(false);

  return (
    <div style={{ paddingBottom: '24px' }}>
      <GreetingHeader onOpenNotifications={() => onNavigate('notifications')} />

      <div style={{ padding: '4px 16px', display: 'flex', flexDirection: 'column', gap: '14px' }}>
        {/* Title Row */}
        <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'flex-start' }}>
          <div>
            <h1
              style={{
                fontSize: '22px',
                fontWeight: 700,
                lineHeight: '28px',
                letterSpacing: '-0.025em',
                color: theme.colors.textPrimary,
              }}
            >
              Climate Shield
            </h1>
            <p style={{ fontSize: '12px', color: theme.colors.textMuted }}>Farm Weather Intelligence</p>
          </div>
          <div style={{ textAlign: 'right' }}>
            <div style={{ fontSize: '12px', fontWeight: 700, color: theme.colors.textPrimary }}>
              {USER_PROFILE.farmName}
            </div>
            <div style={{ fontSize: '11px', color: theme.colors.textMuted }}>{USER_PROFILE.farmLocation}</div>
          </div>
        </div>

        {/* Plot Selector */}
        <div style={{ display: 'flex', gap: '8px', overflowX: 'auto' }}>
          {['E1', 'E2', 'E3', 'E4'].map((code) => {
            const active = selectedPlot === code;
            return (
              <button
                key={code}
                onClick={() => setSelectedPlot(code)}
                style={{
                  padding: '6px 14px',
                  borderRadius: theme.radii.pill,
                  backgroundColor: active ? theme.colors.primary : theme.colors.white,
                  color: active ? theme.colors.white : theme.colors.textSecondary,
                  border: active ? 'none' : `1px solid ${theme.colors.borderGray}`,
                  fontSize: '12px',
                  fontWeight: 600,
                }}
              >
                Plot {code}
              </button>
            );
          })}
        </div>

        {/* Weather Hero Card */}
        <div
          style={{
            borderRadius: theme.radii.card,
            background: 'linear-gradient(155deg, #3086CD 0%, #1B68B2 55%, #165494 100%)',
            padding: '18px',
            color: theme.colors.white,
            boxShadow: '0 12px 30px rgba(27, 104, 178, 0.25)',
          }}
        >
          <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}>
            <div>
              <div
                style={{
                  fontFamily: theme.typography.fontDisplay,
                  fontSize: '14px',
                  fontWeight: 500,
                  color: 'rgba(255,255,255,0.9)',
                }}
              >
                {USER_PROFILE.weatherLocation}
              </div>
              <div
                style={{
                  fontFamily: theme.typography.fontDisplay,
                  fontSize: '32px',
                  fontWeight: 700,
                  lineHeight: '42px',
                  letterSpacing: '-0.04em',
                }}
              >
                28°C
              </div>
              <div style={{ fontSize: '11px', color: 'rgba(255,255,255,0.85)' }}>Clear/Mild</div>
            </div>
            <img src={theme.icons.sunBrightness} alt="" style={{ width: 42, height: 42, filter: 'brightness(0) invert(1)' }} />
          </div>

          <div
            style={{
              display: 'grid',
              gridTemplateColumns: 'repeat(3, 1fr)',
              gap: '8px',
              marginTop: '14px',
              paddingTop: '12px',
              borderTop: '1px solid rgba(255,255,255,0.2)',
            }}
          >
            <div>
              <div style={{ fontSize: '10px', color: 'rgba(255,255,255,0.78)' }}>Humidity</div>
              <div style={{ fontSize: '14px', fontWeight: 700, marginTop: '2px' }}>62%</div>
            </div>
            <div>
              <div style={{ fontSize: '10px', color: 'rgba(255,255,255,0.78)' }}>Rainfall</div>
              <div style={{ fontSize: '14px', fontWeight: 700, marginTop: '2px' }}>0.0 mm</div>
            </div>
            <div>
              <div style={{ fontSize: '10px', color: 'rgba(255,255,255,0.78)' }}>Wind Speed</div>
              <div style={{ fontSize: '14px', fontWeight: 700, marginTop: '2px' }}>12 km/h</div>
            </div>
          </div>
        </div>

        {/* Hourly Forecast */}
        <div className="card-flat" style={{ padding: '14px 16px' }}>
          <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginBottom: '12px' }}>
            <h2 style={{ fontSize: '14px', fontWeight: 700, color: theme.colors.textPrimary }}>Hourly Forecast</h2>
            <span style={{ fontSize: '11px', color: theme.colors.textMuted }}>Next 5 hours</span>
          </div>
          <div style={{ display: 'grid', gridTemplateColumns: 'repeat(5, 1fr)', gap: '6px' }}>
            {HOURLY_FORECAST.map((h) => (
              <div
                key={h.time}
                style={{
                  backgroundColor: theme.colors.bgCardSubtle,
                  borderRadius: '12px',
                  padding: '8px 4px',
                  display: 'flex',
                  flexDirection: 'column',
                  alignItems: 'center',
                  gap: '5px',
                }}
              >
                <span style={{ fontSize: '10px', fontWeight: 600, color: theme.colors.textMuted }}>{h.time}</span>
                <img
                  src={h.icon === 'sun' ? theme.icons.sunBrightness : theme.icons.cloudOutline}
                  alt=""
                  style={{ width: 16, height: 16 }}
                />
                <span style={{ fontSize: '12px', fontWeight: 700, color: theme.colors.textPrimary }}>{h.temp}</span>
                <span style={{ fontSize: '10px', fontWeight: 600, color: theme.colors.blue }}>{h.rain}</span>
              </div>
            ))}
          </div>
        </div>

        {/* 7-Day Forecast */}
        <div className="card-flat" style={{ padding: '14px 16px' }}>
          <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginBottom: '10px' }}>
            <h2 style={{ fontSize: '14px', fontWeight: 700, color: theme.colors.textPrimary }}>7-Day Forecast</h2>
            <button
              onClick={() => setShowFullForecast((v) => !v)}
              style={{ fontSize: '11px', fontWeight: 600, color: theme.colors.primary }}
            >
              {showFullForecast ? 'Collapse' : 'View Full Forecast'}
            </button>
          </div>
          <div style={{ display: 'flex', flexDirection: 'column', gap: '8px' }}>
            {WEEKLY_FORECAST.slice(0, showFullForecast ? 4 : 4).map((d) => (
              <div
                key={d.day}
                style={{
                  display: 'grid',
                  gridTemplateColumns: '52px 1fr 84px 36px',
                  alignItems: 'center',
                  padding: '6px 0',
                  borderBottom: '1px solid #F1F5F9',
                  fontSize: '12px',
                }}
              >
                <span style={{ fontWeight: 700, color: theme.colors.textPrimary }}>{d.day}</span>
                <span style={{ color: theme.colors.textMuted }}>{d.condition}</span>
                <span style={{ fontWeight: 600, color: theme.colors.textCharcoal, textAlign: 'right' }}>
                  {d.range}
                </span>
                <span style={{ fontWeight: 600, color: theme.colors.blue, textAlign: 'right' }}>{d.rain}</span>
              </div>
            ))}
          </div>
        </div>

        {/* Alerts & Farm Climate Insights */}
        <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: '10px' }}>
          <div
            className="card-flat"
            style={{
              padding: '12px',
              backgroundColor: theme.colors.bgAmberSoft,
              borderColor: 'rgba(254, 243, 199, 0.9)',
            }}
          >
            <div style={{ fontSize: '11px', fontWeight: 700, color: theme.colors.amber }}>Weather Alerts</div>
            <div style={{ fontSize: '12px', fontWeight: 700, color: theme.colors.textPrimary, marginTop: '6px' }}>
              Moderate Rain Expected
            </div>
            <div style={{ fontSize: '10.5px', color: theme.colors.textMuted, marginTop: '4px' }}>
              Today, 2 PM – 8 PM
            </div>
          </div>

          <div
            className="card-flat"
            style={{
              padding: '12px',
              backgroundColor: theme.colors.primaryTintSoft,
              borderColor: theme.colors.primaryBorderSoft,
            }}
          >
            <div style={{ fontSize: '11px', fontWeight: 700, color: theme.colors.primaryDeep }}>
              Farm Climate Insights
            </div>
            <div style={{ fontSize: '10.5px', fontWeight: 700, color: theme.colors.primary, marginTop: '6px' }}>
              Tomato • Flowering
            </div>
            <div style={{ fontSize: '10.5px', lineHeight: '15px', color: theme.colors.forestText, marginTop: '4px' }}>
              Rain is likely this evening. Ensure proper drainage in the field.
            </div>
          </div>
        </div>

        {/* Virtual Weather Station */}
        <div className="card-flat" style={{ padding: '14px 16px' }}>
          <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'flex-start' }}>
            <div>
              <div style={{ fontSize: '12px', fontWeight: 700, color: theme.colors.textPrimary }}>
                Virtual {selectedPlot} Weather Station
              </div>
              <div style={{ fontSize: '10.5px', color: theme.colors.textPlaceholder, marginTop: '2px' }}>
                Hardware: Not Connected
              </div>
            </div>
            <span
              className="pill-badge"
              style={{
                backgroundColor: theme.colors.bgLavender,
                color: theme.colors.purple,
                fontSize: '9.5px',
                letterSpacing: '0.025em',
              }}
            >
              SIMULATION MODE
            </span>
          </div>

          <div
            style={{
              display: 'grid',
              gridTemplateColumns: 'repeat(3, 1fr)',
              gap: '8px',
              marginTop: '12px',
              paddingTop: '10px',
              borderTop: '1px solid #F1F5F9',
              fontSize: '12px',
              fontWeight: 700,
              color: theme.colors.textPrimary,
            }}
          >
            <div>27.0°C</div>
            <div>61%</div>
            <div>0.0 mm</div>
          </div>
        </div>
      </div>
    </div>
  );
};
