# Copyright 2021 Google LLC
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

describe service('redis'), :if => os[:family] == 'debian' do
  it { should be_enabled }
  it { should be_running }
end

describe service('nginx'), :if => os[:family] == 'debian' do
  it { should be_enabled }
  it { should be_running }
end

describe command("dpkg --compare-versions \"$(dpkg-query -W -f='${Version}' nginx)\" ge 1.30.7") do
  its(:exit_status) { should eq 0 }
end

describe 'PHP 8.3 Version and Extensions' do
  describe package('php8.3-fpm') do
    it { should be_installed }
  end

  describe package('php8.1-common') do
    it { should_not be_installed }
  end

  describe command("dpkg --compare-versions \"$(dpkg-query -W -f='${Version}' php8.3-common)\" ge 8.3.37") do
    its(:exit_status) { should eq 0 }
  end

  describe command('php -m') do
    its(:stdout) { should match /^mcrypt$/ }
    its(:stdout) { should match /^igbinary$/ }
    its(:stdout) { should match /^sqlsrv$/ }
    its(:stdout) { should match /^pdo_sqlsrv$/ }
    its(:stdout) { should match /^pdo_mysql$/ }
    its(:stdout) { should match /^mongodb$/ }
  end

  describe command('COMPOSER_ALLOW_SUPERUSER=1 composer --version --no-ansi') do
    its(:stdout) { should match /^Composer version 2\.11\.3\b/ }
    its(:exit_status) { should eq 0 }
  end

  describe command('COMPOSER_ALLOW_SUPERUSER=1 composer --working-dir=/opt/dreamfactory check-platform-reqs --lock --no-dev') do
    its(:exit_status) { should eq 0 }
  end
end
