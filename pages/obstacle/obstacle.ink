<script def>
{
  "navigationBarTitleText": "避障",
  "description": "识别前方最近障碍与危险，播报方向、距离与绕行建议。",
  "schema": {
    "data": {
      "type": "object",
      "properties": {
        "status": { "type": "string", "description": "当前状态提示文字" },
        "busy": { "type": "boolean", "description": "是否正在拍摄/分析" },
        "resultText": { "type": "string", "description": "视觉解说结果（短口播）" },
        "modeBadge": { "type": "string", "description": "live 真实 / demo 演示" },
        "hasResult": { "type": "boolean", "description": "是否已有结果" }
      },
      "required": ["status", "busy", "resultText", "modeBadge", "hasResult"]
    }
  }
}
</script>

<script setup>
import wx from 'wx';
import { safeBack } from '../../utils/gesture.js';
import { gestureKeyDown, gestureKeyUp, shellInstallKeyboard, shellRemoveKeyboard, gestureVoiceWakeup } from '../../utils/page-shell.js';
import { acquireCameraContext, isCameraAvailable, takePhoto, pathToBase64 } from '../../utils/camera.js';
import { describeImage } from '../../utils/vision.js';
import { speak } from '../../utils/tts.js';

const PROMPT = `你是为视障用户服务的导盲视觉助手。看这张眼镜第一人称画面，只输出不超过50字的中文短句，指出前方最近的障碍或危险、相对方向（左/中/右）与大致距离，并给一句行动建议。不要Markdown、不要列点、不要表情符号。`;

export default {
  data: {
    status: '短按拍摄并播报 · 双击退出',
    busy: false,
    resultText: '',
    modeBadge: 'demo',
    hasResult: false
  },
  onLoad() {
    console.log('避障 页面加载');
    this.cameraCtx = acquireCameraContext();
  },
  onUnload() {
    shellRemoveKeyboard(this);
  },
  onShow() { shellInstallKeyboard(this); },
  onHide() { shellRemoveKeyboard(this); },
  onKeyDown: gestureKeyDown,
  onKeyUp: gestureKeyUp,
  onVoiceWakeup: gestureVoiceWakeup,

  doCapture() {
    const self = this;
    if (this.data.busy) return;
    self.setData({ busy: true, status: '正在拍摄并分析…', resultText: '', hasResult: false });
    if (!isCameraAvailable() || !self.cameraCtx) {
      // 无相机能力时，直接走视觉兜底（未配 Key 会返回演示解说），保证流程可演示
      describeImage('', PROMPT).then(function (r) { self._onVision(r); });
      return;
    }
    takePhoto(self.cameraCtx, {
      success: function (res) {
        const path = (res && (res.tempImagePath || res.path || res.tempFilePath)) || '';
        let dataUrl = '';
        try { dataUrl = path ? pathToBase64(path) : ''; } catch (e) { dataUrl = ''; }
        if (dataUrl && dataUrl.indexOf && dataUrl.indexOf('data:') !== 0) {
          dataUrl = 'data:image/jpeg;base64,' + dataUrl;
        }
        describeImage(dataUrl, PROMPT).then(function (r) { self._onVision(r); });
      },
      fail: function (err) {
        const msg = (err && (err.errMsg || err.message)) || '拍摄失败';
        self.setData({ busy: false, status: '拍摄失败：' + msg + '（已切演示）' });
        describeImage('', PROMPT).then(function (r) { self._onVision(r); });
      }
    });
  },

  _onVision(r) {
    const text = (r && r.text) ? r.text : '暂时看不清，请再试一次';
    const badge = (r && r.mode) ? r.mode : 'demo';
    this.setData({ busy: false, resultText: text, modeBadge: badge, hasResult: true, status: (r && r.ok) ? '已生成播报' : '演示模式' });
    speak(text);
  },

  goHome() { wx.redirectTo({ url: '/pages/index/index' }); },

  handleTap() { this.doCapture(); },
  handleDoubleTap() { this.goHome(); },
  handleSwipe() { this.goHome(); }
}
</script>

<page>
  <view class="container">
    <text class="title">避障</text>
    <text class="instruction">识别前方最近障碍与危险，播报方向、距离与绕行建议。</text>
    <text class="gesture-hint">短按：拍摄并播报 ｜ 双击：返回主页</text>

    <view class="status-box">
      <text class="status-text">{{status}}</text>
      <text class="badge">模式：{{modeBadge}} ｜ 避障模式</text>
    </view>

    <view class="result-box" ink:if="{{hasResult}}">
      <text class="result-text">{{resultText}}</text>
    </view>

    <view class="button-group">
      <button bindtap="doCapture" disabled="{{busy}}" class="capture-btn" data-gesture-ignore="1">拍摄并播报</button>
      <button bindtap="goHome" class="home-btn" data-gesture-ignore="1">返回主页</button>
    </view>

    <view class="sim-tap" bindtap="handleTap" bindlongpress="handleDoubleTap" data-gesture-ignore="1">
      <text class="sim-tap-text">仿真：点此=短按（拍摄播报）｜ 长按=退出</text>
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
