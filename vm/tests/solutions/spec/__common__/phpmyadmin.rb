# Copyright 2026 Google LLC
#
# Licensed under the Apache License, Version 2.0 (the "License");
# you may not use this file except in compliance with the License.
# You may obtain a copy of the License at
#
#      http://www.apache.org/licenses/LICENSE-2.0
#
# Unless required by applicable law or agreed to in writing, software
# distributed under the License is distributed on an "AS IS" BASIS,
# WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
# See the License for the specific language governing permissions and
# limitations under the License.

require 'spec_helper'

describe 'phpMyAdmin 5.2.3 and Composer Security' do
  describe file('/opt/c2d/downloads/phpmyadmin/index.php') do
    it { should be_file }
  end

  describe file('/tmp/composer.phar') do
    it { should_not exist }
  end

  describe command(<<-'CMD') do
    php -r '
      define("VERSION_SUFFIX", "");
      require "/opt/c2d/downloads/phpmyadmin/vendor/autoload.php";
      if (PhpMyAdmin\Version::VERSION !== "5.2.3") {
        fwrite(STDERR, "Unexpected phpMyAdmin version: " . PhpMyAdmin\Version::VERSION . PHP_EOL);
        exit(1);
      }
      $twig = new Twig\Environment(new Twig\Loader\ArrayLoader(["t" => "{{ \"ok\" }}"]));
      $twig->addExtension(new PhpMyAdmin\Twig\Extensions\I18nExtension());
      if ($twig->render("t") !== "ok") {
        exit(1);
      }
      if (!PhpMyAdmin\Plugins\Export\ExportPdf::isAvailable()) {
        fwrite(STDERR, "ExportPdf::isAvailable() returned false" . PHP_EOL);
        exit(1);
      }
      foreach ([
        "TCPDF",
        "PragmaRX\\Google2FAQRCode\\Google2FA",
        "BaconQrCode\\Renderer\\ImageRenderer",
        "CodeLts\\U2F\\U2FServer\\U2FServer",
        "Webauthn\\PublicKeyCredentialCreationOptions",
      ] as $cls) {
        if (!class_exists($cls)) {
          fwrite(STDERR, "Missing runtime class: $cls" . PHP_EOL);
          exit(1);
        }
      }
      // Every entry below must be present in both installed.json and composer.lock
      // and satisfy its minimum patched version. Symfony floors below apply to the
      // 5.4.x branch pinned by phpMyAdmin 5.2.3 (6.4.x / 7.x have separate floors).
      $requiredMins = [
        "twig/twig" => "3.26.0",
        "symfony/process" => "5.4.51",
        "symfony/filesystem" => "5.4.56",
        "symfony/expression-language" => "5.4.54",
        "symfony/cache" => "5.4.52",
        "symfony/config" => "5.4.56",
        "paragonie/sodium_compat" => "1.24.0",
        "tecnickcom/tcpdf" => "6.8.0",
        "pragmarx/google2fa-qrcode" => "0",
        "bacon/bacon-qr-code" => "0",
        "code-lts/u2f-php-server" => "0",
        "web-auth/webauthn-lib" => "0",
      ];
      foreach ([
        "/opt/c2d/downloads/phpmyadmin/vendor/composer/installed.json",
        "/opt/c2d/downloads/phpmyadmin/composer.lock",
      ] as $path) {
        $data = json_decode(file_get_contents($path), true, 512, JSON_THROW_ON_ERROR);
        if (!empty($data["packages-dev"])) {
          fwrite(STDERR, "Unexpected packages-dev in $path" . PHP_EOL);
          exit(1);
        }
        $pkgs = $data["packages"] ?? $data;
        $versions = [];
        foreach ($pkgs as $p) {
          if (isset($p["name"], $p["version"])) {
            $versions[$p["name"]] = ltrim($p["version"], "v");
          }
        }
        foreach ($requiredMins as $name => $minVer) {
          if (!isset($versions[$name])) {
            fwrite(STDERR, "Required package $name not found in $path" . PHP_EOL);
            exit(1);
          }
          if ($minVer !== "0" && version_compare($versions[$name], $minVer, "<")) {
            fwrite(STDERR, "Vulnerable $name {$versions[$name]} (< $minVer) in $path" . PHP_EOL);
            exit(1);
          }
        }
      }
      echo "OK";
    '
  CMD
    its(:exit_status) { should eq 0 }
    its(:stdout) { should eq 'OK' }
  end
end
