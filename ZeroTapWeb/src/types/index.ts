// ZeroTap WebSocket 프로토콜 타입
// macOS 앱 Protocol/Messages.swift와 동일한 구조

export interface ButtonItem {
  id: string;
  label: string;
  iconName: string;
  action: ActionItem;
  pageId?: string;
  position: number;
}

export type ActionItem =
  | 'none'
  | 'obsScene'
  | 'obsToggleSource'
  | 'obsRecord'
  | 'obsStream'
  | 'spotifyPlay'
  | 'spotifyNext'
  | 'spotifyPrevious'
  | 'mediaPlayPause'
  | 'mediaVolumeUp'
  | 'mediaVolumeDown'
  | 'folder';

export interface Profile {
  id: string;
  name: string;
  gridColumns: number;
  gridRows: number;
  buttons: ButtonItem[];
  createdAt: string;
  updatedAt: string;
}

export type ConnectionState =
  | 'disconnected'
  | 'connecting'
  | 'connected'
  | 'error';

export interface Message {
  type: string;
  payload: Record<string, string>;
  timestamp: number;
}

export type ServerMessageType =
  | 'connection:ack'
  | 'profile:sync'
  | 'profile:updated'
  | 'button:state';

export type ClientMessageType =
  | 'connection:hello'
  | 'button:press'
  | 'button:release'
  | 'profile:switch';
