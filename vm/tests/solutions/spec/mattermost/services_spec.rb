# Copyright 2020 Google LLC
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

describe service('mattermost.service'), :if => os[:family] == 'debian' do
  it { should be_enabled }
  it { should be_running }
end

describe service('mysql.service'), :if => os[:family] == 'debian' do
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
