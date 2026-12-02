# Focused spec: loads the real Xenqu::Models::Tracking_Item::Form class
# (lib/models/base.rb + lib/models/tracking.rb) without booting the whole gem.
#
# Run from the gem root:
#   rspec -I lib spec/models/tracking_form_path_present_spec.rb
# or, if the rspec binstub cannot resolve the gem:
#   ruby -I lib -e 'require "rspec/core"; exit RSpec::Core::Runner.run(ARGV)' spec/models/tracking_form_path_present_spec.rb

require 'rest-client'
require 'simple_oauth'
require 'models/base'
require 'models/tracking'

describe Xenqu::Models::Tracking_Item::Form do

   describe '.path_present?' do
      let( :form ) { described_class }

      it 'is false for a missing key' do
         data = { 'name' => { 'type' => 'text', 'value' => 'Ann' } }

         form.path_present?( data, ['email'] ).should == false
         form.path_present?( data, ['name', 'missing'] ).should == false
      end

      it 'is true for a leaf key stored as literal nil' do
         data = { 'nickname' => nil }

         form.path_present?( data, ['nickname'] ).should == true
         # resolve_path cannot tell this from missing, which is why path_present? exists
         form.resolve_path( data, ['nickname'] ).should be_nil
         form.resolve_path( data, ['email'] ).should be_nil
      end

      it 'is true for an emptied form widget under children' do
         data = {
            'section' => {
               'type'     => 'section',
               'children' => {
                  'first_name' => { 'type' => 'text', 'value' => nil }
               }
            }
         }

         form.path_present?( data, ['section', 'first_name'] ).should == true
         form.path_present?( data, ['section', 'last_name'] ).should == false
         form.resolve_path( data, ['section', 'first_name'] ).should be_nil
      end

      it 'is false when an intermediate node is nil' do
         data = { 'section' => nil }

         form.path_present?( data, ['section', 'first_name'] ).should == false
      end

      it 'does not change resolve_path behavior' do
         data = { 'section' => { 'children' => { 'a' => { 'type' => 'text', 'value' => 'x' } } } }

         form.resolve_path( data, ['section', 'a'] ).should == 'x'
         lambda { form.resolve_path( data, ['section', 'nope'], false ) }.should raise_error( Xenqu::Models::Tracking_Item::Form::NoPath )
      end
   end

end
