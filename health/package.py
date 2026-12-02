#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
HealthGuardian（RealtimeHeartNative）内测 IPA 打包脚本。
对齐 DailyCameraNew `package.py`：pod install → archive → development 导出 → 蒲公英（可选）→ 钉钉（可选）。

环境变量（可选覆盖默认值，与 DailyCameraNew 共用蒲公英 / 钉钉）：
  IOS_SCHEME / IOS_BUILD_CONFIGURATION  默认 Production + Release；内测可 IOS_SCHEME=RealtimeHeartNative-Staging
  IOS_DEVELOPMENT_TEAM  默认 BQP79U9YF4
  PGYER_API_KEY / DINGTALK_WEBHOOK  未设置时使用与 DailyCameraNew 相同配置

用法：python3 package.py
No external dependencies required (uses urllib standard library).

Features:
- Dynamically detects the .xcworkspace and .xcodeproj files in the root folder
- Queries xcodebuild to automatically determine the correct Scheme
- Runs `pod install` to update dependencies
- Runs `xcodebuild archive` to build the .xcarchive
- Dynamically creates a development ExportOptions.plist
- Exports xcarchive into an IPA
- Uploads IPA to Pgyer (v2 API)
- Sends DingTalk Robot notification with download shortcut and QR code
"""

import os
import sys
import subprocess
import plistlib
import shutil
import json
import uuid
import time
import urllib.request
import urllib.parse
from datetime import datetime
from pathlib import Path
from typing import Optional

# Configuration（内测 development 导出；Team 与 RealtimeHeartNative.xcodeproj 一致）
# Release 真机：Manual + enlisttestdeficie（与 RealtimeHeartNative Release 配置一致）
EXPORT_TEAM_ID = os.environ.get("IOS_EXPORT_TEAM_ID", "Y45C25U4KC")
PROVISIONING_PROFILE_NAME = os.environ.get("IOS_PROVISIONING_PROFILE", "enlisttestdeficie")
TEAM_ID = os.environ.get("IOS_DEVELOPMENT_TEAM", EXPORT_TEAM_ID)
# 与 DailyCameraNew/package.py 相同（可用环境变量覆盖）
_DEFAULT_PGYER_API_KEY = "dd7735483778b03e4ea7e53b6016b37a"
_DEFAULT_DINGTALK_WEBHOOK = (
    "https://oapi.dingtalk.com/robot/send?access_token="
    "29eb807cfc2b32a18f637f8391314b895d8acb435f1f188e01d5aca261b990c0"
)
PGYER_API_KEY = os.environ.get("PGYER_API_KEY", _DEFAULT_PGYER_API_KEY).strip()
DINGTALK_WEBHOOK = os.environ.get("DINGTALK_WEBHOOK", _DEFAULT_DINGTALK_WEBHOOK).strip()

class IPAPackager:
    def __init__(self):
        self.project_root = Path(__file__).parent.absolute()
        self.archive_dir = self.project_root / "build" / "ios" / "archive"
        self.export_dir = self.project_root / "build" / "ios" / "ipa"
        self.temp_export_plist = self.project_root / "build" / "temp_ExportOptions.plist"
        
        # 1. Detect Workspace
        self.workspace_name = self.detect_workspace()
        if not self.workspace_name:
            self.log("No .xcworkspace found in the root directory!", is_error=True)
            sys.exit(1)
            
        # 2. Detect Scheme
        self.scheme_name = os.environ.get("IOS_SCHEME", "").strip() or self.detect_scheme()
        if not self.scheme_name:
            self.log("No suitable Scheme could be detected!", is_error=True)
            sys.exit(1)

        # 3. Build configuration（对齐 TVControl：Staging Archive=Release-Staging，Production=Release）
        explicit_cfg = os.environ.get("IOS_BUILD_CONFIGURATION", "").strip()
        if explicit_cfg:
            self.build_configuration = explicit_cfg
        elif "Staging" in self.scheme_name:
            self.build_configuration = "Release-Staging"
        else:
            self.build_configuration = "Release"
            
        # 4. Detect Project Metadata fallbacks
        self.detected_version, self.detected_build, self.detected_app_name, self.detected_bundle_id = self.detect_project_metadata()

    def detect_workspace(self):
        workspaces = [w.name for w in self.project_root.glob("*.xcworkspace") if not w.name.startswith("Pods")]
        if workspaces:
            self.log(f"Detected workspace: {workspaces[0]}")
            return workspaces[0]
        return None

    def detect_scheme(self):
        try:
            self.log(f"Querying schemes for workspace: {self.workspace_name}...")
            output = subprocess.check_output(
                ["xcodebuild", "-list", "-workspace", self.workspace_name],
                cwd=self.project_root,
                text=True
            )
            lines = output.splitlines()
            schemes = []
            in_schemes_section = False
            for line in lines:
                line_strip = line.strip()
                if "Schemes:" in line:
                    in_schemes_section = True
                    continue
                if in_schemes_section:
                    if line.startswith("        ") and line_strip:
                        schemes.append(line_strip)
                    elif not line.startswith("        ") and line_strip and len(schemes) > 0:
                        # Left the indented schemes block
                        break
            
            if not schemes:
                return None

            for preferred in ("RealtimeHeartNative-Production", "RealtimeHeartNative-Staging"):
                if preferred in schemes:
                    self.log(f"Selected Scheme (TVControl-style): {preferred}")
                    return preferred
                
            base_name = Path(self.workspace_name).stem
            # 1. Look for exact match with workspace name
            for s in schemes:
                if s == base_name:
                    self.log(f"Selected Scheme (matching workspace): {s}")
                    return s
            # 2. Look for case-insensitive match
            for s in schemes:
                if s.lower() == base_name.lower():
                    self.log(f"Selected Scheme (matching workspace case-insensitive): {s}")
                    return s
            # 3. Filter out known pods / framework schemes
            ignored_schemes = {
                "Pods", "SnapKit", "Alamofire", "Bugly", "Kingfisher", "IQKeyboardManager",
                "TZImagePickerController", "HelaGuadSDK", "AnuraHealthBridge", "BDASignalSDK",
                "CryptoSwift", "FCUUID", "HandyJSON", "Starscream", "SVProgressHUD",
                "SwifterSwift", "SwiftyJSON", "Pods-RealtimeHeartNative",
            }
            filtered = [s for s in schemes if not s.startswith("Pods-") and s not in ignored_schemes]
            if filtered:
                self.log(f"Selected Scheme (filtered): {filtered[0]}")
                return filtered[0]
                
            self.log(f"Selected Scheme (fallback first): {schemes[0]}")
            return schemes[0]
        except Exception as e:
            self.log(f"Failed to query schemes: {e}", is_error=True)
        return None

    def detect_project_metadata(self):
        """
        Dynamically detects project version, build number, display name, and bundle ID from project.pbxproj
        """
        name = Path(self.workspace_name).stem
        version = "1.0.0"
        build_number = "1"
        display_name = name
        bundle_id = ""
        
        xcodeproj_paths = list(self.project_root.glob("*.xcodeproj"))
        if xcodeproj_paths:
            pbxproj_path = xcodeproj_paths[0] / "project.pbxproj"
            if pbxproj_path.exists():
                try:
                    with open(pbxproj_path, "r", encoding="utf-8") as f:
                        for line in f:
                            line = line.strip()
                            if "PRODUCT_BUNDLE_IDENTIFIER =" in line:
                                val = line.split("=", 1)[1].replace(";", "").strip().strip('"').strip("'")
                                if val and not val.endswith("Tests") and not val.endswith("Test"):
                                    bundle_id = val
                            elif "MARKETING_VERSION =" in line:
                                val = line.split("=", 1)[1].replace(";", "").strip().strip('"').strip("'")
                                if val:
                                    version = val
                            elif "CURRENT_PROJECT_VERSION =" in line:
                                val = line.split("=", 1)[1].replace(";", "").strip().strip('"').strip("'")
                                if val:
                                    build_number = val
                except Exception as e:
                    print(f"[Warning] Failed to parse project.pbxproj: {e}")

        print(f"[{datetime.now().strftime('%H:%M:%S')}] 🔍 Detected Version: {version}, Build: {build_number}, Bundle ID: {bundle_id}")
        return version, build_number, display_name, bundle_id

    def log(self, msg, is_error=False):
        prefix = "❌" if is_error else "✅"
        print(f"[{datetime.now().strftime('%H:%M:%S')}] {prefix} {msg}")

    def clean_build_folder(self):
        build_dir = self.project_root / "build"
        if build_dir.exists():
            self.log(f"Cleaning build folder: {build_dir}")
            try:
                shutil.rmtree(build_dir)
                self.log("Clean build folder done.")
            except Exception as e:
                self.log(f"Failed to delete build folder: {e}", is_error=True)
                return False
        return True

    def run_command_live(self, cmd):
        self.log(f"Executing: {' '.join(cmd)}")
        try:
            process = subprocess.Popen(
                cmd,
                cwd=self.project_root,
                stdout=subprocess.PIPE,
                stderr=subprocess.STDOUT,
                text=True,
                bufsize=1,
                universal_newlines=True
            )
            for line in process.stdout:
                print(line, end="")
            process.wait()
            return process.returncode == 0
        except Exception as e:
            self.log(f"Exception executing command {cmd}: {e}", is_error=True)
            return False

    def build_ios_archive(self):
        """Runs pod install and xcodebuild archive"""
        self.log("=" * 60)
        self.log("Step 1: Running pod install and building Xcode archive...")
        self.log("=" * 60)

        # Execute pod install if pod is installed on the system
        if shutil.which("pod") is not None:
            if not self.run_command_live(["pod", "install"]):
                self.log("pod install failed, but continuing to build...", is_error=True)
        else:
            self.log("CocoaPods ('pod') is not installed on this system. Skipping 'pod install'.")

        if not self.clean_build_folder():
            return False

        # Create target directories
        self.archive_dir.mkdir(parents=True, exist_ok=True)

        cmd = [
            "xcodebuild",
            "-workspace", self.workspace_name,
            "-scheme", self.scheme_name,
            "-configuration", self.build_configuration,
            "archive",
            "-archivePath", str(self.archive_dir / f"{self.scheme_name}.xcarchive"),
            "-allowProvisioningUpdates"
        ]
        self.log(f"Executing: {' '.join(cmd)}")

        try:
            success = self.run_command_live(cmd)
            if not success:
                self.log("xcodebuild archive failed", is_error=True)
                return False

            # Verify archive exists
            archive_path = self.find_xcarchive()
            if archive_path and archive_path.exists():
                self.log(f"Confirmed archive path: {archive_path.name}")
                return True
            else:
                self.log("Failed to find xcarchive in build directory.", is_error=True)
                return False

        except Exception as e:
            self.log(f"Exception while running Xcode build: {e}", is_error=True)
            return False

    def find_xcarchive(self):
        if not self.archive_dir.exists():
            return None
        archives = list(self.archive_dir.glob("*.xcarchive"))
        if not archives:
            return None
        # Use the latest one if multiple exist
        archives.sort(key=lambda x: x.stat().st_mtime, reverse=True)
        return archives[0]

    def get_app_info(self, archive_path):
        apps_dir = archive_path / "Products" / "Applications"
        if not apps_dir.exists():
            return self.detected_version, self.detected_build, self.detected_app_name, self.detected_bundle_id
        apps = list(apps_dir.glob("*.app"))
        if not apps:
            return self.detected_version, self.detected_build, self.detected_app_name, self.detected_bundle_id
        
        info_plist = apps[0] / "Info.plist"
        if not info_plist.exists():
            return self.detected_version, self.detected_build, self.detected_app_name, self.detected_bundle_id

        try:
            with open(info_plist, "rb") as f:
                data = plistlib.load(f)
            version = data.get("CFBundleShortVersionString") or self.detected_version
            build_number = data.get("CFBundleVersion") or self.detected_build
            name = data.get("CFBundleDisplayName") or data.get("CFBundleName") or self.detected_app_name
            bundle_id = data.get("CFBundleIdentifier") or self.detected_bundle_id
            return version, build_number, name, bundle_id
        except Exception as e:
            self.log(f"Failed to read Info.plist: {e}", is_error=True)
            return self.detected_version, self.detected_build, self.detected_app_name, self.detected_bundle_id

    def generate_export_options_plist(self, bundle_id: Optional[str] = None):
        self.log("Generating ExportOptions.plist dynamically...")
        bid = bundle_id or self.detected_bundle_id or "com.enlist.test.deficie"
        plist_content = {
            'destination': 'export',
            'method': 'development',
            'signingStyle': 'manual',
            'stripSwiftSymbols': True,
            'teamID': EXPORT_TEAM_ID,
            'compileBitcode': False,
            'thinning': '<none>',
            'provisioningProfiles': {
                bid: PROVISIONING_PROFILE_NAME,
            },
        }
        self.log(
            f"Export signing: team={EXPORT_TEAM_ID}, profile={PROVISIONING_PROFILE_NAME}, bundle={bid}"
        )
        self.temp_export_plist.parent.mkdir(parents=True, exist_ok=True)
        try:
            with open(self.temp_export_plist, 'wb') as f:
                plistlib.dump(plist_content, f)
        except AttributeError:
            plistlib.writePlist(plist_content, str(self.temp_export_plist))

    def export_ipa(self, archive_path):
        self.log("=" * 60)
        self.log("Step 2: Exporting IPA using development method...")
        self.log("=" * 60)

        bundle_id = getattr(self, "_export_bundle_id", None) or self.detected_bundle_id
        self.generate_export_options_plist(bundle_id=bundle_id)

        # Output directory for xcodebuild
        temp_export_dir = self.export_dir / "temp_out"
        if temp_export_dir.exists():
            shutil.rmtree(temp_export_dir)
        temp_export_dir.mkdir(parents=True, exist_ok=True)

        cmd = [
            "xcodebuild",
            "-exportArchive",
            "-archivePath", str(archive_path),
            "-exportPath", str(temp_export_dir),
            "-exportOptionsPlist", str(self.temp_export_plist),
            "-allowProvisioningUpdates"
        ]
        self.log(f"Executing: {' '.join(cmd)}")

        try:
            success = self.run_command_live(cmd)
            if not success:
                self.log("xcodebuild exportArchive failed!", is_error=True)
                return None

            # Find exported ipa
            ipas = list(temp_export_dir.glob("*.ipa"))
            if not ipas:
                self.log("No IPA file found in export path.", is_error=True)
                return None

            # Clean up temp plist
            if self.temp_export_plist.exists():
                os.remove(self.temp_export_plist)

            return ipas[0]

        except Exception as e:
            self.log(f"Exception during IPA export: {e}", is_error=True)
            return None

    def rename_and_move_ipa(self, temp_ipa_path, version, build_number, app_name):
        timestamp = datetime.now().strftime("%Y%m%d_%H%M%S")
        safe_name = app_name.replace(" ", "_").replace("/", "_")
        new_name = f"{safe_name}_V{version}_Build{build_number}_{timestamp}.ipa"
        final_path = self.project_root / "build" / new_name
        
        try:
            shutil.move(str(temp_ipa_path), str(final_path))
            # Clean up temp export dir
            shutil.rmtree(temp_ipa_path.parent)
            self.log(f"Successfully exported IPA: {final_path}")
            self.log(f"File size: {final_path.stat().st_size / 1024 / 1024:.2f} MB")
            return final_path
        except Exception as e:
            self.log(f"Failed to move/rename IPA: {e}", is_error=True)
            return temp_ipa_path

    def upload_to_pgyer(self, ipa_path):
        self.log("=" * 60)
        self.log("Step 3: Uploading IPA to Pgyer...")
        self.log("=" * 60)

        # 1. Get COS Token
        self.log("Requesting upload token from Pgyer...")
        token_url = "https://www.pgyer.com/apiv2/app/getCOSToken"
        token_data = urllib.parse.urlencode({
            '_api_key': PGYER_API_KEY,
            'buildType': 'ios'
        }).encode('utf-8')

        req = urllib.request.Request(token_url, data=token_data, headers={
            'Content-Type': 'application/x-www-form-urlencoded'
        })

        try:
            with urllib.request.urlopen(req) as response:
                res_body = json.loads(response.read().decode('utf-8'))
            if res_body.get('code') != 0:
                self.log(f"Failed to get Pgyer upload token: {res_body}", is_error=True)
                return None
        except Exception as e:
            self.log(f"Network error getting Pgyer upload token: {e}", is_error=True)
            return None

        upload_data = res_body['data']
        endpoint = upload_data['endpoint']
        params = upload_data['params']

        # 2. Upload file to Tencent Cloud COS (Multipart form upload)
        boundary = f"Boundary-{uuid.uuid4().hex}"
        parts = []
        
        # Pgyer/COS requires fields key, signature, x-cos-security-token to be before the file content
        form_fields = {
            'key': params['key'],
            'signature': params['signature'],
            'x-cos-security-token': params['x-cos-security-token']
        }
        
        for name, value in form_fields.items():
            parts.append(b'--' + boundary.encode('utf-8'))
            parts.append(f'Content-Disposition: form-data; name="{name}"'.encode('utf-8'))
            parts.append(b'')
            parts.append(str(value).encode('utf-8'))
            
        parts.append(b'--' + boundary.encode('utf-8'))
        parts.append(f'Content-Disposition: form-data; name="file"; filename="{ipa_path.name}"'.encode('utf-8'))
        parts.append(b'Content-Type: application/octet-stream')
        parts.append(b'')
        
        with open(ipa_path, 'rb') as f:
            parts.append(f.read())
            
        parts.append(b'--' + boundary.encode('utf-8') + b'--')
        parts.append(b'')
        
        body = b'\r\n'.join(parts)
        self.log("Uploading file to COS storage...")
        
        upload_req = urllib.request.Request(endpoint, data=body)
        upload_req.add_header('Content-Type', f'multipart/form-data; boundary={boundary}')
        upload_req.add_header('Content-Length', str(len(body)))
        
        try:
            with urllib.request.urlopen(upload_req) as response:
                status = response.status
                if status not in (200, 204):
                    self.log(f"COS upload response status invalid: {status}", is_error=True)
                    return None
                self.log("Upload file transfer completed.")
        except Exception as e:
            self.log(f"Exception during COS file upload: {e}", is_error=True)
            return None

        # 3. Wait for Pgyer to process and publish
        build_key = params['key'].split('.')[0]
        build_info_url = f"https://www.pgyer.com/apiv2/app/buildInfo?_api_key={PGYER_API_KEY}&buildKey={build_key}"
        self.log("Waiting for Pgyer processing to finish...")
        
        for i in range(30):
            time.sleep(3)
            try:
                info_req = urllib.request.Request(build_info_url)
                with urllib.request.urlopen(info_req) as response:
                    info_res = json.loads(response.read().decode('utf-8'))
                
                code = info_res.get('code')
                if code == 0:
                    self.log("Pgyer published successfully!")
                    return info_res['data']
                elif code == 1247:
                    # Still publishing, sleep and retry
                    continue
                else:
                    self.log(f"Failed to verify build status: {info_res}", is_error=True)
                    return None
            except Exception as e:
                self.log(f"Checking build status encountered error: {e}", is_error=True)
                
        self.log("Timed out waiting for Pgyer to publish.", is_error=True)
        return None

    def get_git_commits(self):
        try:
            cmd = ["git", "log", "-n", "2", "--pretty=format:%h - %an: %s (%cr)"]
            output = subprocess.check_output(cmd, cwd=self.project_root, text=True)
            commits = [line.strip() for line in output.split('\n') if line.strip()]
            while len(commits) < 2:
                commits.append("N/A")
            return commits
        except Exception as e:
            self.log(f"Failed to get git log: {e}", is_error=True)
            return ["N/A", "N/A"]

    def send_dingtalk_notification(self, success, app_name=None, app_version=None, pgyer_data=None, error_msg="", bundle_id=None, ipa_size=None):
        if not DINGTALK_WEBHOOK:
            return
        self.log("=" * 60)
        self.log("Step 4: Sending DingTalk notification...")
        self.log("=" * 60)

        if app_name is None:
            app_name = self.detected_app_name
        if app_version is None:
            app_version = self.detected_version
        if bundle_id is None:
            bundle_id = getattr(self, 'detected_bundle_id', 'N/A')

        # Fallback to pgyer buildFileSize if ipa_size not explicitly passed
        if not ipa_size and pgyer_data:
            build_size = pgyer_data.get('buildFileSize')
            if build_size:
                try:
                    bytes_val = float(build_size)
                    ipa_size = f"{bytes_val / (1024 * 1024):.2f} MB"
                except (ValueError, TypeError):
                    ipa_size = str(build_size)

        build_time = datetime.now().strftime("%Y-%m-%d %H:%M:%S")
        git_commits = self.get_git_commits()
        git_section = f"#### 📋 Git 最近提交记录:\n1. `{git_commits[0]}`\n2. `{git_commits[1]}`"
        size_line = f"- **安装包大小**: {ipa_size}\n" if ipa_size else ""

        if success and pgyer_data:
            qr_code_url = pgyer_data.get('buildQRCodeURL', '')
            shortcut_url = pgyer_data.get('buildShortcutUrl', '')
            download_url = f"https://www.pgyer.com/{shortcut_url}" if shortcut_url else qr_code_url
            
            markdown_text = (
                f"### [Robot] {app_name} iOS 原生打包成功! 🎉\n\n"
                f"- **应用名称**: {app_name}\n"
                f"- **应用版本**: {app_version}\n"
                f"{size_line}"
                f"- **包名**: {bundle_id}\n"
                f"- **打包时间**: {build_time}\n\n"
                f"{git_section}\n\n"
                f"--- \n\n"
                f"📥 **[点击去往下载地址]({download_url})**\n\n"
                f"![QR Code]({qr_code_url})\n"
            )
        else:
            markdown_text = (
                f"### [Robot] {app_name} iOS 原生打包失败 ❌\n\n"
                f"- **应用名称**: {app_name}\n"
                f"{size_line}"
                f"- **包名**: {bundle_id}\n"
                f"- **错误原因**: {error_msg}\n"
                f"- **失败时间**: {build_time}\n\n"
                f"{git_section}\n\n"
            )

        payload = {
            "msgtype": "markdown",
            "markdown": {
                "title": "原生打工包",
                "text": markdown_text
            },
            "at": {
                "isAtAll": True
            }
        }

        try:
            req = urllib.request.Request(
                DINGTALK_WEBHOOK,
                data=json.dumps(payload).encode('utf-8'),
                headers={'Content-Type': 'application/json'}
            )
            with urllib.request.urlopen(req) as response:
                result = json.loads(response.read().decode('utf-8'))
                if result.get('errcode') == 0:
                    self.log("DingTalk notification sent successfully!")
                else:
                    self.log(f"DingTalk notification failed: {result}", is_error=True)
        except Exception as e:
            self.log(f"Exception sending DingTalk notification: {e}", is_error=True)

    def check_environment(self):
        """Checks if all required system tools are installed and available"""
        tools = {
            "git": "Please install Git (https://git-scm.com/downloads).",
            "xcodebuild": "Xcode Command Line Tools are required. Please install Xcode or run: xcode-select --install"
        }
        
        success = True
        for tool, instruction in tools.items():
            if shutil.which(tool) is None:
                self.log(f"Required system tool '{tool}' is missing!", is_error=True)
                print(f"👉 Instructions: {instruction}\n")
                success = False
                
        if sys.version_info.major < 3:
            self.log("Python 3 is required to run this script.", is_error=True)
            success = False
            
        return success

    def run(self, local_only=False):
        # Check environment first
        if not self.check_environment():
            return False

        # 1. Build
        if not self.build_ios_archive():
            if not local_only:
                self.send_dingtalk_notification(success=False, error_msg="Xcodebuild archive stage failed.")
            return False

        # 2. Find Archive
        archive_path = self.find_xcarchive()
        if not archive_path:
            if not local_only:
                self.send_dingtalk_notification(success=False, error_msg="Could not find generated xcarchive.")
            return False

        # 3. Read App info
        version, build_number, app_name, bundle_id = self.get_app_info(archive_path)
        self._export_bundle_id = bundle_id

        # 4. Export IPA
        temp_ipa = self.export_ipa(archive_path)
        if not temp_ipa:
            if not local_only:
                self.send_dingtalk_notification(success=False, app_name=app_name, app_version=version, error_msg="Exporting IPA via xcodebuild failed.", bundle_id=bundle_id)
            return False

        # 5. Rename IPA
        final_ipa = self.rename_and_move_ipa(temp_ipa, version, build_number, app_name)

        # 6. Upload（可选）
        ipa_size_str = None
        if final_ipa and final_ipa.exists():
            ipa_size_str = f"{final_ipa.stat().st_size / (1024 * 1024):.2f} MB"
            self.log(f"Local IPA ready: {final_ipa}")

        if local_only:
            return bool(final_ipa and final_ipa.exists())

        pgyer_data = self.upload_to_pgyer(final_ipa)
        if not pgyer_data:
            self.send_dingtalk_notification(
                success=False, app_name=app_name, app_version=version,
                error_msg="Uploading to Pgyer failed.", bundle_id=bundle_id
            )
            return False

        # 7. Notify Success
        self.send_dingtalk_notification(
            success=True, app_name=app_name, app_version=version,
            pgyer_data=pgyer_data, bundle_id=bundle_id, ipa_size=ipa_size_str
        )
        return True

def main():
    import argparse
    parser = argparse.ArgumentParser(description="Auto Package and Upload Native iOS IPA")
    parser.add_argument(
        '--test-upload',
        type=str,
        nargs='?',
        const='',
        help='Test upload a specific IPA file or the latest IPA in build folder'
    )
    parser.add_argument(
        '--local-only',
        action='store_true',
        help='Build and export IPA locally without uploading or sending notifications'
    )
    args = parser.parse_args()

    if args.local_only and args.test_upload is not None:
        parser.error('--local-only cannot be combined with --test-upload')
    
    packager = IPAPackager()
    
    if args.test_upload is not None:
        ipa_path = None
        if args.test_upload:
            ipa_path = Path(args.test_upload)
        else:
            # Find latest IPA in build folder
            ipas = list(packager.project_root.glob("build/*.ipa"))
            if ipas:
                ipas.sort(key=lambda x: x.stat().st_mtime, reverse=True)
                ipa_path = ipas[0]
                packager.log(f"Found latest IPA: {ipa_path.name}")
            else:
                packager.log("No IPA file found in build directory to test upload.", is_error=True)
                sys.exit(1)
        
        ipa_size_str = None
        if ipa_path and ipa_path.exists():
            ipa_size_str = f"{ipa_path.stat().st_size / (1024 * 1024):.2f} MB"

        pgyer_data = packager.upload_to_pgyer(ipa_path)
        if pgyer_data:
            packager.send_dingtalk_notification(success=True, app_name=f"{packager.detected_app_name}(测试)", pgyer_data=pgyer_data, ipa_size=ipa_size_str)
            sys.exit(0)
        else:
            packager.send_dingtalk_notification(success=False, app_name=f"{packager.detected_app_name}(测试)", error_msg="Test upload failed.", ipa_size=ipa_size_str)
            sys.exit(1)
    else:
        success = packager.run(local_only=args.local_only)
        sys.exit(0 if success else 1)

if __name__ == "__main__":
    main()
