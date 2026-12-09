<script def>
{
  "navigationBarTitleText": "助盲向导",
  "description": "助盲向导主页，选择避障、读文字、场景描述、指向引导四种视觉辅助模式。",
  "schema": {
    "data": {
      "type": "object",
      "properties": {
        "status": { "type": "string", "description": "顶部状态文字" },
        "selectedIndex": { "type": "number", "description": "当前高亮功能索引" },
        "menuItems": {
          "type": "array",
          "description": "四种模式入口",
          "items": {
            "type": "object",
            "properties": {
              "id": { "type": "string", "description": "页面标识" },
              "label": { "type": "string", "description": "显示文字" },
              "route": { "type": "string", "description": "跳转路径" },
              "selectedClass": { "type": "string", "description": "高亮样式" }
            }
          }
        }
      },
      "required": ["status", "selectedIndex", "menuItems"]
    }
  }
}
</script>

<script setup>
import wx from 'wx';
import { safeBack } from '../../utils/gesture.js';
import { gestureKeyDown, gestureKeyUp, shellInstallKeyboard, shellRemoveKeyboard, gestureVoiceWakeup } from '../../utils/page-shell.js';
import { speak } from '../../utils/tts.js';

export default {
  data: {
    status: '让眼镜看见，让语音带路',
    selectedIndex: 0,
    menuItems: [
      { id: 'obstacle', label: '① 避障', route: '/pages/obstacle/obstacle', selectedClass: 'menu-item selected' },
      { id: 'read_text', label: '② 读文字', route: '/pages/read_text/read_text', selectedClass: 'menu-item' },
      { id: 'scene', label: '③ 场景描述', route: '/pages/scene/scene', selectedClass: 'menu-item' },
      { id: 'point', label: '④ 指向引导', route: '/pages/point/point', selectedClass: 'menu-item' }
    ]
  },
  onLoad() { console.log('助盲向导主页加载'); },
  onShow() { shellInstallKeyboard(this); },
  onHide() { shellRemoveKeyboard(this); },
  onUnload() { shellRemoveKeyboard(this); },
  onKeyDown: gestureKeyDown,
  onKeyUp: gestureKeyUp,
  onVoiceWakeup: gestureVoiceWakeup,

  _applySelect(idx) {
    const items = this.data.menuItems.map((m, i) => Object.assign({}, m, { selectedClass: i === idx ? 'menu-item selected' : 'menu-item' }));
    this.setData({ selectedIndex: idx, menuItems: items });
  },
  enterSelected() {
    const m = this.data.menuItems[this.data.selectedIndex];
    if (m) { speak(m.label + '模式'); wx.redirectTo({ url: m.route }); }
  },
  goMode(e) {
    const url = e.currentTarget.dataset.route;
    if (url) wx.redirectTo({ url: url });
  },
  handleTap() { this.enterSelected(); },
  handleSwipe(dir) {
    let i = this.data.selectedIndex;
    if (dir === 'up' || dir === 'left') i = (i + 3) % 4; else i = (i + 1) % 4;
    this._applySelect(i);
  },
  handleDoubleTap() { speak('已退出助盲向导'); }
}
</script>

<page>
  <view class="container">
    <text class="title">助盲向导</text>
    <text class="instruction">{{status}}</text>
    <text class="gesture-hint">短按：进入选中 ｜ 滑动：切换 ｜ 双击：退出</text>

    <view class="button-group">
      <view ink:for="{{menuItems}}" ink:key="id" ink:for-item="item">
        <button bindtap="goMode" data-route="{{item.route}}" class="{{item.selectedClass}}" data-gesture-ignore="1">{{item.label}}</button>
      </view>
    </view>

    <view class="sim-tap" bindtap="handleTap" bindlongpress="handleDoubleTap" data-gesture-ignore="1">
      <text class="sim-tap-text">仿真：点此=短按（进入选中模式）</text>
    </view>
  </view>
</page>

<style>
.container { display: flex; flex-direction: column; align-items: center; padding: 20px; background-color: #000000; height: 100%; }
.title { font-size: 28px; font-weight: bold; color: var(--color-primary, #40FF5E); margin-bottom: 8px; }
.instruction { font-size: 20px; color: #FFFFFF; margin-bottom: 14px; text-align: center; }
.gesture-hint { font-size: 15px; color: #E6E6E6; margin-bottom: 12px; text-align: center; }
.status-box { width: 100%; background-color: #1a1a1a; border: 3px solid var(--color-primary, #40FF5E); border-radius: 12px; padding: 18px; margin-bottom: 14px; text-align: center; box-sizing: border-box; }
.status-text { font-size: 24px; color: #7DFF90; font-weight: bold; line-height: 1.6; display: block; }
.badge { font-size: 15px; color: #E6E6E6; display: block; margin-top: 6px; }
.result-box { width: 100%; background-color: #121212; border: 2px solid #333333; border-radius: 12px; padding: 16px; margin-bottom: 14px; box-sizing: border-box; }
.result-text { font-size: 21px; color: #FFFFFF; line-height: 1.6; display: block; }
.button-group { display: flex; flex-direction: column; gap: 12px; width: 100%; }
button { padding: 16px; border-radius: 12px; border: 3px solid; font-size: 20px; color: #000000; }
button[disabled] { opacity: 0.4; }
.capture-btn { background-color: var(--color-primary, #40FF5E); border-color: var(--color-primary, #40FF5E); }
.home-btn { background-color: #333333; border-color: #666666; color: #FFFFFF; }
.sim-tap { width: 100%; padding: 12px; background-color: rgba(64,255,94,0.12); border: 2px dashed var(--color-primary,#40FF5E); border-radius: 12px; text-align: center; margin-top: 8px; box-sizing: border-box; }
.sim-tap-text { font-size: 15px; color: #7DFF90; }
.menu-item { width: 100%; margin-bottom: 12px; }
.menu-item.selected { border: 3px solid var(--color-primary,#40FF5E); }
</style>
