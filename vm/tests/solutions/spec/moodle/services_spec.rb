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

describe service('mysql'), :if => os[:family] == 'debian' do
  it { should be_enabled }
  it { should be_running }
end

describe service('apache2'), :if => os[:family] == 'debian' do
  it { should be_enabled }
  it { should be_running }
end

describe 'Moodle Version and Composer Security' do
  describe file('/var/www/html/version.php') do
    its(:content) { should match /\$release\s*=\s*'4\.5\.16\b/ }
  end

  describe command(<<-'CMD') do
    ver="$(php -r '$l = json_decode(file_get_contents("/var/www/html/composer.lock"), true, 512, JSON_THROW_ON_ERROR); foreach (array_merge($l["packages"] ?? [], $l["packages-dev"] ?? []) as $p) { if (($p["name"] ?? "") === "symfony/process") { echo ltrim($p["version"], "v"); exit(0); } } exit(1);')"
    dpkg --compare-versions "$ver" ge 6.4.14
  CMD
    its(:exit_status) { should eq 0 }
  end
end
