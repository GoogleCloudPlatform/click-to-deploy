# Copyright 2019 Google LLC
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

describe service('apache2.service'), :if => os[:family] == 'debian' do
  it { should be_enabled }
  it { should be_running }
end

describe service('mysql.service'), :if => os[:family] == 'debian' do
  it { should be_enabled }
  it { should be_running }
end

describe 'Mautic Version and Composer Security' do
  describe file('/var/www/html/mautic/app/release_metadata.json') do
    its(:content) { should match /"version"\s*:\s*"6\.0\.10"/ }
  end

  describe command('find /var/www/html/mautic/vendor -name composer.lock') do
    its(:exit_status) { should eq 0 }
    its(:stdout) { should eq '' }
  end

  describe command(<<-'CMD') do
    php -r '
      require "/var/www/html/mautic/vendor/autoload.php";
      if (JmesPath\Env::search("a.b", ["a" => ["b" => "ok"]]) !== "ok") {
        fwrite(STDERR, "JmesPath runtime check failed" . PHP_EOL);
        exit(1);
      }
      foreach ([
        Aws\Sdk::class,
        Mautic\CoreBundle\MauticCoreBundle::class,
        Symfony\Component\Process\Process::class,
      ] as $cls) {
        if (!class_exists($cls)) {
          fwrite(STDERR, "Missing runtime class: $cls" . PHP_EOL);
          exit(1);
        }
      }
      $requiredMins = [
        "mtdowling/jmespath.php" => "2.9.1",
        "symfony/process" => "6.4.14",
      ];
      foreach ([
        "/var/www/html/mautic/vendor/composer/installed.json",
        "/var/www/html/mautic/composer.lock",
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
          if (version_compare($versions[$name], $minVer, "<")) {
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
