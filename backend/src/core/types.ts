/** Runtime configuration supplied by Workers env vars/secrets or process.env. */
export interface Env {
  LLM_BASE_URL?: string;
  LLM_API_KEY?: string;
  LLM_MODEL?: string;

  ASR_BASE_URL?: string;
  ASR_API_KEY?: string;
  ASR_MODEL?: string;

  TTS_BASE_URL?: string;
  TTS_API_KEY?: string;
  TTS_MODEL?: string;

  REALTIME_MODEL?: string;

  ALLOWED_ORIGIN?: string;
  GATEWAY_TOKEN?: string;
  ALLOW_BYOK?: string;
}

/** Provider family used for key resolution and error mapping. */
export type ProviderKind = 'LLM' | 'ASR' | 'TTS';
