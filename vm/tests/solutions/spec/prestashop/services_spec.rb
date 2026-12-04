# Copyright 2018 Google LLC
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

describe service('mysql.service'), :if => os[:family] == 'debian' do
  it { should be_enabled }
  it { should be_running }
end

describe service('apache2.service'), :if => os[:family] == 'debian' do
  it { should be_enabled }
  it { should be_running }
end

describe 'PrestaShop Version and Composer Security' do
  describe file('/var/www/html/app/metadata.json') do
    its(:content) { should match /"version"\s*:\s*"9\.2\.1"/ }
  end

  describe file('/var/www/html/composer.lock') do
    it { should be_file }
  end

  describe command('find /var/www/html/modules /var/www/html/vendor -name composer.lock') do
    its(:exit_status) { should eq 0 }
    its(:stdout) { should eq '' }
  end

  describe command(<<-'CMD') do
    php -r '
      $paths = array_merge(
        [
          "/var/www/html/composer.lock",
          "/var/www/html/vendor/composer/installed.json",
        ],
        glob("/var/www/html/modules/*/vendor/composer/installed.json") ?: []
      );
      $checkedRoot = 0;
      foreach ($paths as $path) {
        $data = json_decode(file_get_contents($path), true, 512, JSON_THROW_ON_ERROR);
        $pkgs = array_merge($data["packages"] ?? (array_is_list($data) ? $data : []), $data["packages-dev"] ?? []);
        foreach ($pkgs as $p) {
          if (($p["name"] ?? "") === "symfony/process") {
            $ver = ltrim($p["version"], "v");
            if (version_compare($ver, "6.4.14", "<")) {
              fwrite(STDERR, "Vulnerable symfony/process $ver (< 6.4.14) in $path" . PHP_EOL);
              exit(1);
            }
            if ($path === "/var/www/html/composer.lock" || $path === "/var/www/html/vendor/composer/installed.json") {
              $checkedRoot++;
            }
          }
        }
      }
      if ($checkedRoot < 2) {
        fwrite(STDERR, "Expected symfony/process in root composer.lock and installed.json" . PHP_EOL);
        exit(1);
      }
      echo "OK";
    '
  CMD
    its(:exit_status) { should eq 0 }
    its(:stdout) { should eq 'OK' }
  end
end
