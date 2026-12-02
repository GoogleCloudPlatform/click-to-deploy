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
        $foundTwig = false;
        foreach ($pkgs as $p) {
          $name = $p["name"] ?? "";
          $ver = ltrim($p["version"] ?? "", "v");
          if ($name === "twig/twig") {
            $foundTwig = true;
            if (version_compare($ver, "3.26.0", "<")) {
              fwrite(STDERR, "Vulnerable twig/twig $ver in $path" . PHP_EOL);
              exit(1);
            }
          }
          if ($name === "symfony/process" && version_compare($ver, "5.4.46", "<")) {
            fwrite(STDERR, "Vulnerable symfony/process $ver in $path" . PHP_EOL);
            exit(1);
          }
          if ($name === "tecnickcom/tcpdf" && version_compare($ver, "6.8.0", "<")) {
            fwrite(STDERR, "Vulnerable tecnickcom/tcpdf $ver in $path" . PHP_EOL);
            exit(1);
          }
        }
        if (!$foundTwig) {
          fwrite(STDERR, "twig/twig not found in $path" . PHP_EOL);
          exit(1);
        }
      }
      echo "OK";
    '
  CMD
    its(:exit_status) { should eq 0 }
    its(:stdout) { should eq 'OK' }
  end
end
