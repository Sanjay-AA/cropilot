import React from 'react';
import { theme } from '../theme/theme';
import type { ScreenId } from '../types/navigation';
import { GreetingHeader } from '../components/TopBar';
import { USER_PROFILE } from '../data/mockData';

interface HomeScreenProps {
  onNavigate: (screen: ScreenId) => void;
}

export const HomeScreen: React.FC<HomeScreenProps> = ({ onNavigate }) => {
  return (
    <div style={{ paddingBottom: '20px' }}>
      <GreetingHeader onOpenNotifications={() => onNavigate('notifications')} />

      <div style={{ padding: '4px 16px', display: 'flex', flexDirection: 'column', gap: '14px' }}>
        {/* Weather Hero Card */}
        <div
          style={{
            borderRadius: theme.radii.card,
            background: 'linear-gradient(155deg, #3086CD 0%, #1B68B2 55%, #165494 100%)',
            padding: '18px 18px 16px',
            color: theme.colors.white,
            boxShadow: '0 12px 30px rgba(27, 104, 178, 0.25)',
            position: 'relative',
            overflow: 'hidden',
          }}
        >
          <div
            style={{
              position: 'absolute',
              top: -28,
              right: -20,
              width: 110,
              height: 110,
              borderRadius: '50%',
              background: 'radial-gradient(circle, rgba(255,207,64,0.45) 0%, rgba(255,207,64,0) 70%)',
              pointerEvents: 'none',
            }}
          />

          <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'flex-start' }}>
            <div>
              <div style={{ display: 'flex', alignItems: 'center', gap: '6px' }}>
                <img
                  src={theme.icons.pin}
                  alt=""
                  style={{ width: 12, height: 12, filter: 'brightness(0) invert(1)', opacity: 0.9 }}
                />
                <span
                  style={{
                    fontFamily: theme.typography.fontDisplay,
                    fontSize: '14px',
                    fontWeight: 500,
                    color: 'rgba(255, 255, 255, 0.92)',
                    letterSpacing: '0.015em',
                  }}
                >
                  {USER_PROFILE.weatherLocation}
                </span>
              </div>
              <p
                style={{
                  fontSize: '11px',
                  color: 'rgba(255,255,255,0.75)',
                  marginTop: '4px',
                }}
              >
                {USER_PROFILE.farmName} • Clear sky
              </p>
            </div>

            <div style={{ textAlign: 'right' }}>
              <div
                style={{
                  fontFamily: theme.typography.fontDisplay,
                  fontSize: '34px',
                  fontWeight: 700,
                  lineHeight: '36px',
                  letterSpacing: '-0.04em',
                }}
              >
                28°
              </div>
              <div
                style={{
                  fontFamily: theme.typography.fontDisplay,
                  fontSize: '10px',
                  fontWeight: 500,
                  color: 'rgba(255,255,255,0.9)',
                  marginTop: '2px',
                }}
              >
                Pretty Sunny
              </div>
            </div>
          </div>

          {/* Glass sub-cards */}
          <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: '10px', marginTop: '16px' }}>
            <div
              style={{
                backgroundColor: theme.colors.bgGlass,
                backdropFilter: 'blur(14px)',
                borderRadius: '14px',
                padding: '10px 12px',
                boxShadow: theme.shadows.glassHeader,
              }}
            >
              <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'flex-start' }}>
                <span
                  style={{
                    fontFamily: theme.typography.fontDisplay,
                    fontSize: '9.5px',
                    fontWeight: 600,
                    lineHeight: '13px',
                    color: theme.colors.textSlate,
                  }}
                >
                  Air Quality
                  <br />
                  Index
                </span>
                <img src={theme.icons.sunBrightness} alt="" style={{ width: 13, height: 13 }} />
              </div>
              <div style={{ display: 'flex', alignItems: 'baseline', gap: '6px', marginTop: '6px' }}>
                <span
                  style={{
                    fontFamily: theme.typography.fontDisplay,
                    fontSize: '17px',
                    fontWeight: 700,
                    color: theme.colors.textDark,
                  }}
                >
                  72
                </span>
                <span style={{ fontSize: '9px', fontWeight: 600, color: theme.colors.textLight }}>
                  Moderate
                </span>
              </div>
              <div
                style={{
                  height: 4,
                  borderRadius: 99,
                  backgroundColor: 'rgba(27,104,178,0.14)',
                  marginTop: '6px',
                  overflow: 'hidden',
                }}
              >
                <div style={{ width: '58%', height: '100%', backgroundColor: '#3086CD', borderRadius: 99 }} />
              </div>
            </div>

            <div
              style={{
                backgroundColor: theme.colors.bgGlass,
                backdropFilter: 'blur(14px)',
                borderRadius: '14px',
                padding: '10px 12px',
                boxShadow: theme.shadows.glassHeader,
              }}
            >
              <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'flex-start' }}>
                <span
                  style={{
                    fontFamily: theme.typography.fontDisplay,
                    fontSize: '9.5px',
                    fontWeight: 600,
                    lineHeight: '13px',
                    color: theme.colors.textSlate,
                  }}
                >
                  Cloud Cover
                </span>
                <img src={theme.icons.cloudOutline} alt="" style={{ width: 13, height: 13 }} />
              </div>
              <div style={{ display: 'flex', alignItems: 'baseline', gap: '6px', marginTop: '14px' }}>
                <span
                  style={{
                    fontFamily: theme.typography.fontDisplay,
                    fontSize: '17px',
                    fontWeight: 700,
                    color: theme.colors.textDark,
                  }}
                >
                  5%
                </span>
                <span style={{ fontSize: '9px', fontWeight: 600, color: theme.colors.textLight }}>
                  Clean
                </span>
              </div>
              <div
                style={{
                  height: 4,
                  borderRadius: 99,
                  backgroundColor: 'rgba(27,104,178,0.14)',
                  marginTop: '6px',
                  overflow: 'hidden',
                }}
              >
                <div style={{ width: '15%', height: '100%', backgroundColor: '#3086CD', borderRadius: 99 }} />
              </div>
            </div>
          </div>
        </div>

        {/* Climate Shield Card */}
        <div className="card" style={{ padding: '16px' }}>
          <div style={{ display: 'flex', alignItems: 'center', gap: '10px', marginBottom: '14px' }}>
            <div
              style={{
                width: 28,
                height: 28,
                borderRadius: theme.radii.md,
                backgroundColor: theme.colors.primaryTint,
                display: 'flex',
                alignItems: 'center',
                justifyContent: 'center',
              }}
            >
              <img src={theme.icons.climateShield} alt="" style={{ width: 16, height: 16 }} />
            </div>
            <h2
              style={{
                fontSize: '14px',
                fontWeight: 700,
                letterSpacing: '-0.025em',
                color: theme.colors.textPrimary,
              }}
            >
              Climate Shield <span style={{ color: '#404040', fontWeight: 600 }}>•</span> E1
            </h2>
          </div>

          <div style={{ display: 'grid', gridTemplateColumns: 'repeat(3, 1fr)', marginBottom: '12px' }}>
            <div style={{ paddingRight: '6px' }}>
              <div style={{ fontSize: '10px', fontWeight: 500, color: theme.colors.textMuted }}>Temperature</div>
              <div style={{ fontSize: '15px', fontWeight: 700, color: theme.colors.textPrimary, marginTop: '3px' }}>
                27.4°C
              </div>
            </div>
            <div style={{ padding: '0 8px', borderLeft: '1px solid #F1F5F9' }}>
              <div style={{ fontSize: '10px', fontWeight: 500, color: theme.colors.textMuted }}>Humidity</div>
              <div style={{ fontSize: '15px', fontWeight: 700, color: theme.colors.textPrimary, marginTop: '3px' }}>
                62%
              </div>
            </div>
            <div style={{ paddingLeft: '8px', borderLeft: '1px solid #F1F5F9' }}>
              <div style={{ fontSize: '10px', fontWeight: 500, color: theme.colors.textMuted }}>Rainfall</div>
              <div style={{ fontSize: '15px', fontWeight: 700, color: theme.colors.textPrimary, marginTop: '3px' }}>
                0.0 mm
              </div>
            </div>
          </div>

          <div
            style={{
              display: 'flex',
              alignItems: 'center',
              gap: '8px',
              marginBottom: '12px',
              fontSize: '12px',
              fontWeight: 700,
              color: theme.colors.textPrimary,
            }}
          >
            <span
              style={{
                width: 8,
                height: 8,
                borderRadius: '50%',
                backgroundColor: theme.colors.primary,
                display: 'inline-block',
              }}
            />
            Clear / Mild
          </div>

          <button className="btn-primary" onClick={() => onNavigate('climate-shield')}>
            <img src={theme.icons.openArrow} alt="" style={{ width: 14, height: 14, filter: 'brightness(0) invert(1)' }} />
            Open Climate Shield
          </button>
        </div>

        {/* Neuro Irrigation Card */}
        <div className="card" style={{ padding: '16px' }}>
          <div style={{ display: 'flex', alignItems: 'center', gap: '10px', marginBottom: '14px' }}>
            <div
              style={{
                width: 28,
                height: 28,
                borderRadius: theme.radii.md,
                backgroundColor: theme.colors.bgBlueSoft,
                display: 'flex',
                alignItems: 'center',
                justifyContent: 'center',
              }}
            >
              <img src={theme.icons.waterDropFilled} alt="" style={{ width: 16, height: 16 }} />
            </div>
            <h2
              style={{
                fontSize: '14px',
                fontWeight: 700,
                letterSpacing: '-0.025em',
                color: theme.colors.textPrimary,
              }}
            >
              Neuro Irrigation <span style={{ color: '#404040', fontWeight: 600 }}>•</span> E2
            </h2>
          </div>

          <div style={{ display: 'grid', gridTemplateColumns: 'repeat(3, 1fr)', marginBottom: '12px' }}>
            <div style={{ paddingRight: '6px' }}>
              <div style={{ fontSize: '10px', fontWeight: 500, color: theme.colors.textMuted }}>Soil Moisture</div>
              <div style={{ fontSize: '15px', fontWeight: 700, color: theme.colors.textPrimary, marginTop: '3px' }}>
                32%
              </div>
            </div>
            <div style={{ padding: '0 8px', borderLeft: '1px solid #F1F5F9' }}>
              <div style={{ fontSize: '10px', fontWeight: 500, color: theme.colors.textMuted }}>Soil Temperature</div>
              <div style={{ fontSize: '15px', fontWeight: 700, color: theme.colors.textPrimary, marginTop: '3px' }}>
                35℃
              </div>
            </div>
            <div style={{ paddingLeft: '8px', borderLeft: '1px solid #F1F5F9' }}>
              <div style={{ fontSize: '10px', fontWeight: 500, color: theme.colors.textMuted }}>Recommended</div>
              <div style={{ fontSize: '15px', fontWeight: 700, color: theme.colors.textPrimary, marginTop: '3px' }}>
                11.5 mm
              </div>
            </div>
          </div>

          <div
            style={{
              display: 'flex',
              alignItems: 'center',
              gap: '8px',
              marginBottom: '12px',
              fontSize: '12px',
              fontWeight: 800,
              color: theme.colors.textPrimary,
            }}
          >
            <span
              style={{
                width: 8,
                height: 8,
                borderRadius: '50%',
                backgroundColor: theme.colors.blue,
                display: 'inline-block',
              }}
            />
            Clear / Mild
          </div>

          <button className="btn-primary" onClick={() => onNavigate('neuro-irrigation')}>
            <img src={theme.icons.openArrow} alt="" style={{ width: 14, height: 14, filter: 'brightness(0) invert(1)' }} />
            Open Neuro Irrigation
          </button>
        </div>
      </div>
    </div>
  );
};
