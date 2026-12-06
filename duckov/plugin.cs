using System.Collections.Generic;
using Duckov.Modding;
using UnityEngine;
using UnityEngine.UI;

namespace SaveMyOled
{
    public class ModBehaviour : Duckov.Modding.ModBehaviour
    {
        const float HIDE_DELAY  = 3f;
        const float FADE_SPEED  = 2f;

        Transform? _hudCanvas;
        Transform? _defaultCrosshair;
        Transform? _hitMarkerRoot;
        Transform? _distanceIndicator;
        Transform? _actionProgress;
        Transform? _actionProgressSlider;
        Transform? _evacuationCountDown;
        Transform? _bulletTypeHud;
        readonly List<CanvasGroup> _fadeGroups = new List<CanvasGroup>();
        float _lastTriggerTime = float.MinValue;
        float _searchCooldown  = 0f;
        const float SEARCH_INTERVAL = 1f;

        static readonly HashSet<KeyCode> IgnoredKeys = new HashSet<KeyCode>
        {
            KeyCode.W, KeyCode.A, KeyCode.S, KeyCode.D,
            KeyCode.Space, KeyCode.Mouse0, KeyCode.Mouse1,
            KeyCode.LeftShift, KeyCode.RightShift,
            KeyCode.C
        };

        static readonly KeyCode[] AllKeyCodes = (KeyCode[])System.Enum.GetValues(typeof(KeyCode));

        void OnEnable()
        {
            _lastTriggerTime = Time.unscaledTime;
            Debug.Log("[SaveMyOled] enabled");
        }

        void OnDisable()
        {
            foreach (var cg in _fadeGroups)
                if (cg != null) cg.alpha = 1f;
        }

        void Update()
        {
            _searchCooldown -= Time.unscaledDeltaTime;
            if (_searchCooldown <= 0f)
            {
                _searchCooldown = SEARCH_INTERVAL;
                FindComponents();
            }

            if (AnyTriggerInput())
                _lastTriggerTime = Time.unscaledTime;
        }

        void LateUpdate()
        {
            UpdateHUDAlpha();
            KeepDefaultCrosshairVisible();
            SuppressExtraAimUI();
            SuppressTransientHudWhenHidden();
            HideDistanceIndicator();
        }

        void FindComponents()
        {
            if (_hudCanvas != null) return;

            var hudGo = FindSceneObject("HUDCanvas");
            if (hudGo == null) return;

            _hudCanvas = hudGo.transform;
            _fadeGroups.Clear();

            for (int i = 0; i < _hudCanvas.childCount; i++)
            {
                var child = _hudCanvas.GetChild(i);
                var cg = child.GetComponent<CanvasGroup>();
                if (cg == null) cg = child.gameObject.AddComponent<CanvasGroup>();
                _fadeGroups.Add(cg);
            }

            var aimMarker = _hudCanvas.Find("AimMarker");
            if (aimMarker != null)
            {
                _defaultCrosshair = aimMarker.Find("NormalPanel/AimMarker/AimMarkerRotateParent/AimMarkerDefault");
                _hitMarkerRoot    = aimMarker.Find("NormalPanel/AimMarker/HitMarkerRoot");
                _actionProgress   = aimMarker.Find("NormalPanel/AimMarker/ActionProgress");
                _distanceIndicator = aimMarker.Find("DistanceIndicator");
            }

            _actionProgressSlider = _hudCanvas.Find("ActionProgress_Slider");
            _evacuationCountDown  = _hudCanvas.Find("EvacuationCountDown");
            _bulletTypeHud        = _hudCanvas.Find("BulletTypeHUD");

            Debug.Log("[SaveMyOled] HUDCanvas ready, fade groups: " + _fadeGroups.Count
                + ", crosshair: " + (_defaultCrosshair != null));
        }

        static GameObject? FindSceneObject(string name)
        {
            var go = GameObject.Find(name);
            if (go != null) return go;

            foreach (var candidate in Resources.FindObjectsOfTypeAll<GameObject>())
            {
                if (candidate.name == name && candidate.scene.IsValid())
                    return candidate;
            }
            return null;
        }

        bool AnyTriggerInput()
        {
            if (!Input.anyKeyDown) return false;
            foreach (var kc in AllKeyCodes)
                if (Input.GetKeyDown(kc) && !IgnoredKeys.Contains(kc))
                    return true;
            return false;
        }

        bool IsHudHidden()
        {
            return Time.unscaledTime - _lastTriggerTime >= HIDE_DELAY;
        }

        void UpdateHUDAlpha()
        {
            if (_fadeGroups.Count == 0) return;
            float idle   = Time.unscaledTime - _lastTriggerTime;
            float target = idle < HIDE_DELAY ? 1f : 0f;

            foreach (var cg in _fadeGroups)
            {
                if (cg == null) continue;
                cg.alpha = Mathf.MoveTowards(
                    cg.alpha, target, FADE_SPEED * Time.unscaledDeltaTime);
            }
        }

        void KeepDefaultCrosshairVisible()
        {
            if (_defaultCrosshair == null) return;

            // activate only parent chain for default crosshair
            var t = _defaultCrosshair;
            while (t != null && t != _hudCanvas)
            {
                if (!t.gameObject.activeSelf) t.gameObject.SetActive(true);
                t = t.parent;
            }

            var cg = _defaultCrosshair.GetComponent<CanvasGroup>();
            if (cg == null) cg = _defaultCrosshair.gameObject.AddComponent<CanvasGroup>();
            cg.ignoreParentGroups = true;
            cg.alpha = 1f;

            foreach (var g in _defaultCrosshair.GetComponentsInChildren<Graphic>(true))
            {
                if (!g.enabled) g.enabled = true;
                var c = g.color;
                if (c.a < 1f) { c.a = 1f; g.color = c; }
            }
        }

        void SuppressExtraAimUI()
        {
            // hit-marker X overlay — not default crosshair
            if (_hitMarkerRoot != null && _hitMarkerRoot.gameObject.activeSelf)
                _hitMarkerRoot.gameObject.SetActive(false);

            // ADS crosshair clone — keep default only
            if (_hudCanvas == null) return;
            var aimMarker = _hudCanvas.Find("AimMarker");
            if (aimMarker == null) return;

            for (int i = 0; i < aimMarker.childCount; i++)
            {
                var child = aimMarker.GetChild(i);
                if (child.name.StartsWith("ADSAimMarker"))
                    child.gameObject.SetActive(false);
            }
        }

        void SuppressTransientHudWhenHidden()
        {
            if (!IsHudHidden()) return;

            SetInactive(_actionProgress);
            SetInactive(_actionProgressSlider);
            SetInactive(_evacuationCountDown);

            if (_bulletTypeHud == null) return;
            SetInactive(_bulletTypeHud.Find("CurrentBulletType"));
            SetInactive(_bulletTypeHud.Find("SelectList"));
        }

        static void SetInactive(Transform? t)
        {
            if (t != null && t.gameObject.activeSelf)
                t.gameObject.SetActive(false);
        }

        void HideDistanceIndicator()
        {
            if (_distanceIndicator == null) return;
            if (_distanceIndicator.gameObject.activeSelf)
                _distanceIndicator.gameObject.SetActive(false);
        }
    }
}
