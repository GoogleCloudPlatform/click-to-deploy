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

describe service('apache2'), :if => os[:family] == 'debian' do
  it { should be_enabled }
  it { should be_running }
end

describe service('mysql'), :if => os[:family] == 'debian' do
  it { should be_enabled }
  it { should be_running }
end

describe 'Drupal Version and Package Manager Test Fixtures' do
  describe file('/var/www/html/core/modules/package_manager/tests/fixtures') do
    it { should_not exist }
  end

  describe command(<<-'CMD') do
    php -r '
      $i = json_decode(file_get_contents("/var/www/html/vendor/composer/installed.json"), true, 512, JSON_THROW_ON_ERROR);
      $pkgs = $i["packages"] ?? $i;
      foreach ($pkgs as $p) {
        if (($p["name"] ?? "") === "drupal/core") {
          echo $p["version"];
          exit($p["version"] === "11.4.14" ? 0 : 1);
        }
      }
      exit(1);
    '
  CMD
    its(:exit_status) { should eq 0 }
    its(:stdout) { should eq '11.4.14' }
  end
end
