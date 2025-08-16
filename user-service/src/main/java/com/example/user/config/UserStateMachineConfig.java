package com.example.user.config;

import com.example.user.model.UserEvent;
import com.example.user.model.UserStatus;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.statemachine.config.EnableStateMachine;
import org.springframework.statemachine.config.StateMachineConfigurerAdapter;
import org.springframework.statemachine.config.builders.StateMachineStateConfigurer;
import org.springframework.statemachine.config.builders.StateMachineTransitionConfigurer;

@Configuration
@EnableStateMachine
public class UserStateMachineConfig extends StateMachineConfigurerAdapter<UserStatus, UserEvent> {

    @Override
    public void configure(StateMachineStateConfigurer<UserStatus, UserEvent> states) throws Exception {
        states
                .withStates()
                .initial(UserStatus.PENDING)
                .states(java.util.EnumSet.allOf(UserStatus.class));
    }

    @Override
    public void configure(StateMachineTransitionConfigurer<UserStatus, UserEvent> transitions) throws Exception {
        transitions
                .withExternal()
                .source(UserStatus.PENDING).target(UserStatus.ACTIVE).event(UserEvent.ACTIVATE)
                .and()
                .withExternal()
                .source(UserStatus.ACTIVE).target(UserStatus.SUSPENDED).event(UserEvent.SUSPEND)
                .and()
                .withExternal()
                .source(UserStatus.ACTIVE).target(UserStatus.DEACTIVATED).event(UserEvent.DEACTIVATE)
                .and()
                .withExternal()
                .source(UserStatus.SUSPENDED).target(UserStatus.ACTIVE).event(UserEvent.REACTIVATE)
                .and()
                .withExternal()
                .source(UserStatus.SUSPENDED).target(UserStatus.DEACTIVATED).event(UserEvent.DEACTIVATE);
    }
}